-- 1. кто оформил не менее 3 выдач за ноябрь 2026?
-- 01.11 включено, 01.12 исключено. этот отчёт для дз 7.
select date_trunc('month',r.issued_at)::date as month,
       e.id as employee_id,e.full_name,count(*) as rentals_count
from rentals r join employees e on r.employee_id=e.id
where r.issued_at >= timestamp '2026-11-01 00:00'
  and r.issued_at < timestamp '2026-12-01 00:00'
group by date_trunc('month',r.issued_at),e.id,e.full_name
having count(*) >= 3
order by rentals_count desc,e.id;

-- 2. какие экземпляры просрочены сильнее среднего к концу 25 ноября?
-- выдачу 17, закрытую 27 ноября, учитываем как открытую на дату отчёта.
with overdue as (
    select r.id as rental_id,ri.unit_id,r.due_at,ri.returned_at,
           timestamp '2026-11-26 00:00' - r.due_at as late
    from rentals r join rental_items ri on ri.rental_id=r.id
    where r.issued_at < timestamp '2026-11-26 00:00'
      and r.due_at < timestamp '2026-11-26 00:00'
      and (ri.returned_at is null or ri.returned_at >= timestamp '2026-11-26 00:00')
)
select rental_id,unit_id,due_at,returned_at,
       round(extract(epoch from late)/86400,2) as late_days
from overdue
where late > (select avg(late) from overdue)
order by late desc,rental_id,unit_id;

-- 3. лента событий: время выдачи и фактического возврата каждого экземпляра.
select r.issued_at as event_at,'выдача' as event_type,ri.unit_id,r.id as rental_id
from rentals r join rental_items ri on ri.rental_id=r.id
union all
select returned_at,'возврат',unit_id,rental_id
from rental_items where returned_at is not null
order by event_at,event_type,unit_id,rental_id;
