## Как запускать

```bash
docker compose up -d
docker compose exec spark spark-submit /opt/app/build_star.py
docker compose exec spark spark-submit /opt/app/build_marts.py
```

Проверка:

```bash
docker compose exec -T postgres psql -U lab -d salesdb < checks/postgres_checks.sql
docker compose exec -T clickhouse clickhouse-client -u lab --password lab --multiquery < checks/clickhouse_checks.sql
```

С нуля: `docker compose down -v`.

PostgreSQL `localhost:5434`, база `salesdb`; ClickHouse `localhost:8123`, база `marts`; логин/пароль `lab`/`lab`.

## Файлы

- `postgres-init/` — создание `mock_data`, загрузка CSV, таблицы звезды
- `clickhouse-init/marts.sql` — таблицы витрин
- `app/build_star.py` — mock_data → звезда
- `app/build_marts.py` — звезда → витрины
- `checks/` — проверочные запросы

## Звезда

Факт `f_sale` (quantity, amount) + измерения `d_customer`, `d_seller`, `d_store`, `d_supplier`, `d_product`, `d_calendar`.

id из CSV не используются (повторяются в каждом файле), ключи по email. Товар в витринах = название + категория + бренд.

## Витрины

`mart_products`, `mart_customers`, `mart_time`, `mart_stores`, `mart_suppliers`, `mart_quality`.

## Результат

- `mock_data`, `f_sale` — 10000 строк
- витрины: products 3233, customers 10000, time 12, stores 10000, suppliers 10000, quality 3233
- корреляция рейтинга и продаж: −0.0016