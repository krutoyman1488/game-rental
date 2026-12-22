-- модели: 20 разных позиций каталога
insert into models (name, category, daily_rate) values
('PlayStation 5', 'консоль', 900),
('PlayStation 4', 'консоль', 450),
('Xbox Series X', 'консоль', 850),
('Xbox Series S', 'консоль', 500),
('Nintendo Switch OLED', 'консоль', 650),
('Nintendo Switch Lite', 'консоль', 400),
('Steam Deck LCD', 'консоль', 800),
('Steam Deck OLED', 'консоль', 950),
('DualSense White', 'геймпад', 250),
('DualSense Black', 'геймпад', 250),
('Xbox Wireless Controller', 'геймпад', 220),
('Nintendo Pro Controller', 'геймпад', 260),
('8BitDo Ultimate', 'геймпад', 200),
('Logitech F310', 'геймпад', 150),
('Razer Wolverine', 'геймпад', 300),
('Logitech G29', 'аксессуар', 700),
('Thrustmaster T150', 'аксессуар', 550),
('PlayStation VR2', 'аксессуар', 1100),
('HyperX Cloud II', 'аксессуар', 200),
('Meta Quest 3', 'аксессуар', 1000);

-- первые 20 экземпляров по одному на модель, остальные дубли популярных моделей
insert into units (model_id, inventory_code)
select case when i <= 20 then i else i - 20 end, 'gp-' || lpad(i::text, 3, '0')
from generate_series(1,32) i order by i;

insert into clients (full_name, email) values
('Антон Жуков','client01@example.test'), ('Мария Волкова','client02@example.test'),
('Иван Беляев','client03@example.test'), ('Вера Соколова','client04@example.test'),
('Алексей Орлов','client05@example.test'), ('Нина Котова','client06@example.test'),
('Артём Романов','client07@example.test'), ('Ольга Егорова','client08@example.test'),
('Павел Морозов','client09@example.test'), ('Дарья Лебедева','client10@example.test'),
('Денис Климов','client11@example.test'), ('Ирина Лукина','client12@example.test'),
('Максим Фомин','client13@example.test'), ('Яна Попова','client14@example.test'),
('Сергей Белов','client15@example.test'), ('Анна Дроздова','client16@example.test'),
('Кирилл Титов','client17@example.test'), ('Елена Зайцева','client18@example.test'),
('Глеб Козлов','client19@example.test'), ('Полина Сафонова',null);

insert into employees (full_name, code) values
('Илья Смирнов','op01'), ('Алина Сидорова','op02'), ('Саша Кравцов','op03'),
('Софья Миронова','op04'), ('Роман Новиков','op05'), ('Михаил Громов','op06'),
('Юлия Соловьёва','op07'), ('Пётр Власов','op08'), ('Лиза Мельникова','op09'),
('Егор Назаров','op10'), ('Ксения Павлова','op11'), ('Виктор Буров','op12'),
('Милана Антонова','op13'), ('Марк Степанов','op14'), ('Наталья Зорина','op15'),
('Андрей Денисов','op16'), ('Тамара Петрова','op17'), ('Влад Чернов','op18'),
('Ася Фёдорова','op19'), ('Олег Тихонов','op20');

-- 24 выдачи, включая обе границы периода
insert into rentals (client_id, employee_id, issued_at, due_at)
select ((i-1)%19)+1,
       case when i<=7 then 1 when i<=12 then 2 when i<=15 then 3
            else i-12 end,
       case when i=1 then timestamp '2026-11-01 00:00'
            when i=24 then timestamp '2026-12-01 00:00'
            else timestamp '2026-11-01 10:00' + (i-1)*interval '1 day' end,
       case when i=1 then timestamp '2026-11-03 00:00'
            when i=24 then timestamp '2026-12-03 00:00'
            else timestamp '2026-11-01 10:00' + (i+1)*interval '1 day' end
from generate_series(1,24) i order by i;

-- единицы 1..24 в выдачах, 18,19,21..24 ещё на руках
-- выдача 17 была закрыта после контрольной даты 25 ноября
insert into rental_items (rental_id, unit_id, rate, returned_at)
select r.id, u.id, m.daily_rate,
       case when r.id in (18,19,21,22,23,24) then null
            when r.id=17 then timestamp '2026-11-27 12:00'
            when r.id=20 then r.due_at+interval '1 day'
            else r.issued_at+interval '1 day' end
from rentals r join units u on u.id=r.id join models m on m.id=u.model_id
order by r.id;

-- несколько дополнительных экземпляров в тех же выдачах
insert into rental_items (rental_id, unit_id, rate, returned_at)
select r.id, u.id, m.daily_rate, r.issued_at + interval '1 day'
from rentals r join units u on u.id=r.id+24 join models m on m.id=u.model_id
where r.id between 1 and 6 order by r.id;
