-- Исходная таблица: ожидается 10000
SELECT count(*) AS mock_data_rows FROM mock_data;

-- Число строк в факте и измерениях звезды
SELECT 'd_customer' AS table_name, count(*) AS rows FROM dwh.d_customer
UNION ALL SELECT 'd_seller',   count(*) FROM dwh.d_seller
UNION ALL SELECT 'd_store',    count(*) FROM dwh.d_store
UNION ALL SELECT 'd_supplier', count(*) FROM dwh.d_supplier
UNION ALL SELECT 'd_product',  count(*) FROM dwh.d_product
UNION ALL SELECT 'd_calendar', count(*) FROM dwh.d_calendar
UNION ALL SELECT 'f_sale',     count(*) FROM dwh.f_sale;

-- У каждой продажи найдены все измерения 
SELECT (SELECT count(*) FROM dwh.f_sale) AS fact_rows,
       (SELECT count(*)
        FROM dwh.f_sale f
        JOIN dwh.d_calendar d ON d.date_key     = f.date_key
        JOIN dwh.d_customer c ON c.customer_key = f.customer_key
        JOIN dwh.d_seller   s ON s.seller_key   = f.seller_key
        JOIN dwh.d_product  p ON p.product_key  = f.product_key
        JOIN dwh.d_store    t ON t.store_key    = f.store_key
        JOIN dwh.d_supplier u ON u.supplier_key = f.supplier_key) AS with_all_dimensions;

-- Суммы в звезде совпадают с исходником
SELECT (SELECT sum(sale_total_price) FROM mock_data) AS source_amount,
       (SELECT sum(amount) FROM dwh.f_sale)          AS fact_amount,
       (SELECT sum(sale_quantity) FROM mock_data)    AS source_units,
       (SELECT sum(quantity) FROM dwh.f_sale)        AS fact_units;
