-- только на отдельной копии тестовой базы.
-- 100000 дополнительных выдач за предыдущие годы, чтобы ноябрь 2026
-- составлял небольшую долю таблицы.
insert into rentals(client_id,employee_id,issued_at,due_at)
select 1+(i%19),1+(i%20),timestamp '2020-01-01' + i*interval '30 minutes',
       timestamp '2020-01-03' + i*interval '30 minutes'
from generate_series(1,100000) i;
analyze rentals;
analyze employees;

-- тот же отчёт 1 из reports.sql до и после индекса.
explain analyze
select date_trunc('month',r.issued_at)::date as month,
       e.id as employee_id,e.full_name,count(*) as rentals_count
from rentals r join employees e on r.employee_id=e.id
where r.issued_at >= timestamp '2026-11-01 00:00'
  and r.issued_at < timestamp '2026-12-01 00:00'
group by date_trunc('month',r.issued_at),e.id,e.full_name
having count(*) >= 3
order by rentals_count desc,e.id;

create index rentals_issued_at_idx on rentals(issued_at);

explain analyze
select date_trunc('month',r.issued_at)::date as month,
       e.id as employee_id,e.full_name,count(*) as rentals_count
from rentals r join employees e on r.employee_id=e.id
where r.issued_at >= timestamp '2026-11-01 00:00'
  and r.issued_at < timestamp '2026-12-01 00:00'
group by date_trunc('month',r.issued_at),e.id,e.full_name
having count(*) >= 3
order by rentals_count desc,e.id;
