-- запускать в одном сеансе на базе после schema.sql и seed.sql.
-- А: новая выдача 101 клиенту 20, оператор 1, свободные экземпляры 31,32.
select r.id,ri.unit_id from rentals r left join rental_items ri on ri.rental_id=r.id
where r.id=101;
begin;
insert into rentals(id,client_id,employee_id,issued_at,due_at)
values (101,20,1,'2026-12-02 10:00','2026-12-04 10:00');
insert into rental_items(rental_id,unit_id,rate)
select 101,u.id,m.daily_rate from units u join models m on m.id=u.model_id
where u.id in (31,32);
commit;
select r.id,ri.unit_id from rentals r left join rental_items ri on ri.rental_id=r.id
where r.id=101 order by ri.unit_id;

-- Б: другая выдача 102, после вставки выдачи используем неправильный id.
-- следующую группу запускать по одному оператору, а не выделять весь блок.
select r.id,ri.unit_id from rentals r left join rental_items ri on ri.rental_id=r.id
where r.id=102;
begin;
insert into rentals(id,client_id,employee_id,issued_at,due_at)
values (102,3,2,'2026-12-02 10:00','2026-12-04 10:00');
select r.id,ri.unit_id from rentals r left join rental_items ri on ri.rental_id=r.id
where r.id=102;
-- отдельная команда с ошибкой внешнего ключа:
insert into rental_items(rental_id,unit_id,rate) values (102,99999,500);
-- после сообщения об ошибке отдельно выполнить:
rollback;
select r.id,ri.unit_id from rentals r left join rental_items ri on ri.rental_id=r.id
where r.id=102;
