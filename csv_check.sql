-- psql из папки проекта, после schema.sql и seed.sql.
select count(*) from units;
\copy units(model_id,inventory_code) from 'import.csv' with (format csv, header true, encoding 'UTF8')
select count(*) from units;
-- ошибка fk во второй строке, должен откатиться весь импорт.
\copy units(model_id,inventory_code) from 'import_bad.csv' with (format csv, header true, encoding 'UTF8')
select count(*) from units;
\copy (select date_trunc('month',r.issued_at)::date as month,e.id as employee_id,e.full_name,count(*) as rentals_count from rentals r join employees e on r.employee_id=e.id where r.issued_at >= timestamp '2026-11-01 00:00' and r.issued_at < timestamp '2026-12-01 00:00' group by date_trunc('month',r.issued_at),e.id,e.full_name having count(*) >= 3 order by rentals_count desc,e.id) to 'report.csv' with (format csv, header true, encoding 'UTF8')
