# pg_test

Тестовый стенд PostgreSQL: схема учёта денежных документов между счетами контрагентов.
Скрипты идемпотентно пересоздают базу `bh_test` и роль `testuser` на сервере `raspi`.

## Требования

- `psql` — проверено на клиенте 16.16 против сервера 15.20 (Debian)
- PostgreSQL 13+ на сервере (используется `DROP DATABASE ... WITH (FORCE)`)
- доступ под `postgres` (пароль берётся из `~/.pgpass`)

## Быстрый старт

```bash
./make.sh
```

`make.sh` переходит в свой каталог, выполняет `00_all.sql` и оставляет
интерактивную сессию psql в базе `bh_test` (опция `-f -`), из которой можно
сразу проверять результат.

Разовый прогон без интерактива:

```bash
psql -h raspi -U postgres -X -v ON_ERROR_STOP=1 -f 00_all.sql < /dev/null
```

## Структура

```
pg_test/
├── 00_all.sql                   точка входа: параметры + \ir остальных файлов
├── 01_create_database_user.sql  пересоздание базы bh_test и роли testuser
├── 02_create_table.sql          подключение к базе, SET ROLE, таблицы/ограничения/индексы/комментарии
├── 03_fill_table.sql            демо-данные
└── make.sh                      запуск из любого каталога
```

Порядок выполнения задан в `00_all.sql`:

```sql
\set ON_ERROR_STOP on

\set dbname bh_test
\set dbuser testuser
\set dbpass password

\ir 01_create_database_user.sql
\ir 02_create_table.sql
\ir 03_fill_table.sql
```

## Параметры

Имена базы, роли и пароль задаются `\set` в `00_all.sql` — единственное место,
где их нужно менять. Файлы 01–03 переменные не объявляют: при запуске без
`00_all.sql` плейсхолдеры `:"dbname"` подставляются буквально и получается
синтаксическая ошибка, поэтому запускать их по отдельности нельзя.

Переопределение из командной строки:

```bash
psql -h raspi -U postgres -X -v dbname=other -v dbuser=user2 -f 00_all.sql
```

## Схема

### documentstate — справочник состояний документа

| Колонка | Тип | Описание |
|---|---|---|
| `id` | smallint, PK | Идентификатор состояния |
| `state` | text, UNIQUE | Наименование: 1 — Введен, 2 — Проведен |

### contragent — контрагенты

| Колонка | Тип | Описание |
|---|---|---|
| `id` | bigint, identity, PK | Идентификатор |
| `name` | text, NOT NULL, UNIQUE | Наименование |

### account — счета контрагентов

| Колонка | Тип | Описание |
|---|---|---|
| `id` | bigint, identity, PK | Идентификатор |
| `contragent_id` | bigint, NOT NULL, FK → contragent.id | Владелец счёта |
| `period` | date, NOT NULL, DEFAULT NOW() | Дата счёта — по задумке текущий день |
| `opening_balance` | bigint, DEFAULT 0 | Входящий остаток |
| `closing_balance` | bigint, DEFAULT 0 | Исходящий остаток |

### document — документы (перемещение денег между счетами)

| Колонка | Тип | Описание |
|---|---|---|
| `id` | bigint, identity, PK | Идентификатор |
| `documentno` | text, NOT NULL, UNIQUE | Номер документа |
| `documentdate` | date | Дата документа |
| `documentstate_id` | smallint, NOT NULL, FK → documentstate.id | Состояние |
| `accounta` | bigint, NOT NULL, FK → account.id | Счёт списания |
| `accountb` | bigint, NOT NULL, FK → account.id | Счёт зачисления |
| `amount` | bigint, NOT NULL | Сумма |

Связь счетов документа: `accounta` — откуда списывается, `accountb` — куда
зачисляется.

## Ограничения и индексы

- Первичные ключи на всех четырёх таблицах.
- `UNIQUE`: `document.documentno`, `contragent.name`, `documentstate.state`.
- `CHECK`: `accounta <> accountb`, `amount > 0`.
- 4 внешних ключа: `account → contragent`, `document → documentstate`,
  `document → account` (для `accounta` и `accountb`).
- Индексы на колонках-ссылках FK (PostgreSQL не создаёт их автоматически):
  `account(contragent_id)`, `document(documentstate_id)`,
  `document(accounta)`, `document(accountb)`.
- Комментарии к таблицам и колонкам заданы через `COMMENT ON` — видны в `\d+`.

## Как это работает

- `01` удаляет базу и роль. Порядок важен: сначала `DROP DATABASE`, потом
  `DROP ROLE` — роль является владельцем базы и без этого не удалится.
- `02` подключается к новой базе (`\c :"dbname"`) и выполняет `SET ROLE :"dbuser"`,
  поэтому все объекты создаются от имени `testuser`, хотя SQL-сессия открыта
  суперпользователем `postgres`.
- `03` заливает демо-данные. Безопасно только в составе полного прогона:
  отдельный запуск продублирует строки.

## Подключение

```bash
# как администратор (пароль из ~/.pgpass)
psql -h raspi -U postgres -d bh_test

# как владелец базы (пароль задаётся при CREATE ROLE)
PGPASSWORD=password psql -h raspi -U testuser -d bh_test
```

## Замечания

- `period` намеренно имеет `DEFAULT NOW()`, то есть дату счёта = текущий день.
- Балансы не связаны с документами технически: предполагается, что
  `closing_balance = opening_balance + проведённые приходы − расходы`, но это
  нигде не проверяется. Проверку можно добавить отдельным тестовым скриптом.
- `help.txt` — вывод `psql --help`, для работы проекта не используется.
