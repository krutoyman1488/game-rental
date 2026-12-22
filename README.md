# геймпрокат

сервис проката игровых консолей, геймпадов и другого игрового оборудования.

## рабочее место

оператор пункта проката принимает клиента, находит нужную модель, проверяет свободные экземпляры, оформляет выдачу и при возврате фиксирует фактическое время. руководителю нужен отчёт по выдачам сотрудников и по просроченным возвратам.

сценарий оформления выдачи:
1. оператор выбирает клиента и свободные экземпляры оборудования.
2. указывает время выдачи и срок возврата.
3. система создаёт запись выдачи и позиции с номерами экземпляров и тарифами.
4. после сохранения экземпляры находятся на руках у клиента.
5. при возврате в позиции записывается время возврата. экземпляр снова свободен.

правила:
- у каждой единицы оборудования свой инвентарный номер;
- выдача относится к одному клиенту и одному сотруднику, но может содержать несколько экземпляров;
- один экземпляр не может одновременно находиться в двух незакрытых выдачах;
- срок возврата должен быть позже времени выдачи, цена за сутки положительная;
- фактический возврат может отсутствовать, пока экземпляр у клиента;
- в позиции хранится тариф на момент выдачи, так как текущий тариф модели может меняться;
- все данные клиентов и сотрудников в примере условные.

## структура базы postgresql

обозначения: pk - первичный ключ, fk - внешний ключ, nn - not null. если null разрешён, это указано отдельно.

| таблица | поля и ограничения |
| --- | --- |
| models | id integer pk; name varchar(100) nn unique; category varchar(30) nn (консоль, геймпад, аксессуар); daily_rate numeric(8,2) nn check > 0 |
| units | id integer pk; model_id integer nn fk models.id; inventory_code varchar(20) nn unique |
| clients | id integer pk; full_name varchar(100) nn; email varchar(120) unique, null разрешён |
| employees | id integer pk; full_name varchar(100) nn; code varchar(15) nn unique |
| rentals | id integer pk; client_id integer nn fk clients.id; employee_id integer nn fk employees.id; issued_at timestamp nn; due_at timestamp nn check > issued_at |
| rental_items | id integer pk; rental_id integer nn fk rentals.id; unit_id integer nn fk units.id; rate numeric(8,2) nn check > 0; returned_at timestamp, null разрешён; unique(rental_id, unit_id) |

в rental_items частичный уникальный индекс по unit_id для строк, где returned_at is null, не даёт выдать занятый экземпляр ещё раз. триггер проверяет, что возврат не раньше выдачи.

## связи

- models.id -> units.model_id (1:N): у модели несколько экземпляров.
- clients.id -> rentals.client_id (1:N): клиент может оформлять много выдач.
- employees.id -> rentals.employee_id (1:N): сотрудник оформляет много выдач.
- rentals.id -> rental_items.rental_id (1:N): выдача состоит из позиций.
- units.id -> rental_items.unit_id (1:N): экземпляр фигурирует в разных выдачах в разное время.
- rentals и units связаны M:N через rental_items.

## отчёт

вопрос: кто из операторов оформил не менее трёх выдач за ноябрь 2026 года? для отчёта используется время issued_at; начало 01.11.2026 включаем, 01.12.2026 исключаем.

## нормализация

если хранить название и категорию консоли в каждой строке выдачи, при изменении модели пришлось бы обновлять много записей. вынесены модели и экземпляры в отдельные таблицы, а состав выдачи хранится в rental_items. имя клиента тоже не дублируется в каждой выдаче. rate в rental_items не является копией текущего тарифа: это история цены конкретной операции.

## er-диаграмма

```mermaid
erDiagram
    models ||--o{ units : has
    clients ||--o{ rentals : orders
    employees ||--o{ rentals : creates
    rentals ||--|{ rental_items : includes
    units ||--o{ rental_items : rented
    models {
        integer id PK
        varchar name UK
        varchar category
        numeric daily_rate
    }
    units {
        integer id PK
        integer model_id FK
        varchar inventory_code UK
    }
    clients {
        integer id PK
        varchar full_name
        varchar email UK
    }
    employees {
        integer id PK
        varchar full_name
        varchar code UK
    }
    rentals {
        integer id PK
        integer client_id FK
        integer employee_id FK
        timestamp issued_at
        timestamp due_at
    }
    rental_items {
        integer id PK
        integer rental_id FK
        integer unit_id FK
        numeric rate
        timestamp returned_at
    }
```

## запуск базы

создать пустую базу `game_rental` в postgresql, затем выполнить schema.sql и seed.sql в указанном порядке. данные сделаны для проверки запросов и не содержат реальной информации.

в psql из папки проекта:

```sh
createdb game_rental
psql -d game_rental -v ON_ERROR_STOP=1 -f schema.sql
psql -d game_rental -v ON_ERROR_STOP=1 -f seed.sql
psql -d game_rental -f check_schema.sql
```

check_schema.sql содержит две намеренно ошибочные команды. их нужно выполнять по отдельности, в режиме autocommit. сохранённый результат находится в check_schema.txt.

проверки выполнены также на postgresql 17.12, в папке приложены журналы check_schema_native.txt и другие check_*_native.txt. файлы check_*.txt без суффикса native содержат читаемую сводку из отдельного запуска PostgreSQL в PGlite.

## дальнейшие части

| дз | файл |
| --- | --- |
| 1 | readme.md |
| 2 | schema.sql, seed.sql, check_schema.sql |
| 3 | queries.sql |
| 4 | reports.sql |
| 5 | transactions.sql |
| 6 | csv_check.sql, csv_check.md, index_check.sql, report.csv |
| 7 | index.html, style.css |
| 8 | app.js, index.html |

для работы со страницей открыть index.html в браузере. сервер и подключение к базе для демонстрации javascript не требуются. массивы взяты из seed.sql, изменения живут в памяти до перезагрузки. отчёт за ноябрь фиксированный.

проверки отдельных частей выполнять на исходных данных после schema.sql и seed.sql. для проверки индекса использовать отдельную копию базы, чтобы дополнительные записи не смешивались с основной демонстрацией.
