-- 1. список для сотрудника. первые 20 экземпляров по категории и id,
-- название, категория, тариф и доступность. этот результат для дз 7.
select u.id,u.inventory_code,m.name,m.category,m.daily_rate,
       case when ri.id is null then 'свободен' else 'на руках' end as status
from units u join models m on u.model_id=m.id
left join rental_items ri on ri.unit_id=u.id and ri.returned_at is null
order by m.category, u.id
limit 20;

-- 2. поиск по названию и доступности. PlayStation / свободен.
-- второй запуск: поменять '%playstation%' на '%xbox%'.
-- часть экземпляров с названием xbox уже у клиента.
select u.id,u.inventory_code,m.name
from units u join models m on m.id=u.model_id
where m.name ilike '%playstation%'
and not exists (select 1 from rental_items ri
                where ri.unit_id=u.id and ri.returned_at is null)
order by m.name,u.id;

-- 3. операции, длительность и статус на фиксированную дату 02.12.2026.
-- выдача 1 возвращена, 18 остаётся открытой.
select r.id as rental_id,ri.unit_id, r.issued_at, r.due_at,ri.returned_at,
       case when ri.returned_at is null then 'на руках' else 'возвращён' end as status,
       (coalesce(ri.returned_at,timestamp '2026-12-02 10:00')::date-r.issued_at::date) as days
from rentals r join rental_items ri on ri.rental_id=r.id
order by r.id,ri.unit_id;
