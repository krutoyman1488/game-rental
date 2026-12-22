select 'models' as table_name, count(*) from models
union all select 'units',count(*) from units
union all select 'clients',count(*) from clients
union all select 'employees',count(*) from employees
union all select 'rentals',count(*) from rentals
union all select 'rental_items',count(*) from rental_items;

select id, full_name, email from clients
where not exists (select 1 from rentals where client_id=clients.id);

-- ошибка check: отрицательный тариф
insert into models(name,category,daily_rate) values ('test','консоль',-1);

-- ошибка fk: несуществующая модель
insert into units(model_id,inventory_code) values (99999,'test');
