-- Число строк в каждой витрине
SELECT 'mart_products' AS mart, count() AS rows FROM marts.mart_products
UNION ALL SELECT 'mart_customers', count() FROM marts.mart_customers
UNION ALL SELECT 'mart_time',      count() FROM marts.mart_time
UNION ALL SELECT 'mart_stores',    count() FROM marts.mart_stores
UNION ALL SELECT 'mart_suppliers', count() FROM marts.mart_suppliers
UNION ALL SELECT 'mart_quality',   count() FROM marts.mart_quality;

-- Топ-10 самых продаваемых продуктов
SELECT place_by_units, product_name, product_category, product_brand, units_sold, sales_amount
FROM marts.mart_products WHERE place_by_units <= 10 ORDER BY place_by_units;

-- Общая выручка по категориям продуктов
SELECT product_category, sum(sales_amount) AS category_amount, sum(units_sold) AS category_units
FROM marts.mart_products GROUP BY product_category ORDER BY category_amount DESC;

-- Средний рейтинг и количество отзывов для каждого продукта
SELECT product_name, product_category, product_brand, round(avg_rating, 2) AS avg_rating, total_reviews
FROM marts.mart_products ORDER BY product_name, product_category, product_brand LIMIT 20;

-- Топ-10 клиентов с наибольшей общей суммой покупок
SELECT place_by_amount, customer_first_name, customer_last_name, customer_email, customer_country, sales_amount
FROM marts.mart_customers WHERE place_by_amount <= 10 ORDER BY place_by_amount;

-- Распределение клиентов по странам
SELECT customer_country, count() AS customers, sum(sales_amount) AS country_amount
FROM marts.mart_customers GROUP BY customer_country ORDER BY customers DESC LIMIT 20;

-- Средний чек для каждого клиента
SELECT customer_email, customer_first_name, customer_last_name, num_sales, avg_sale_amount
FROM marts.mart_customers ORDER BY avg_sale_amount DESC LIMIT 20;

-- Месячные тренды продаж
SELECT period, num_sales, units_sold, sales_amount
FROM marts.mart_time ORDER BY sale_year, sale_month;

-- Годовые тренды продаж
SELECT sale_year, sum(num_sales) AS year_sales, sum(sales_amount) AS year_amount
FROM marts.mart_time GROUP BY sale_year ORDER BY sale_year;

-- Сравнение выручки за разные периоды (с предыдущим месяцем)
SELECT period, sales_amount, prev_month_amount, diff_vs_prev_month, pct_vs_prev_month
FROM marts.mart_time ORDER BY sale_year, sale_month;

-- Средний размер заказа по месяцам
SELECT period, avg_sale_amount, round(avg_units_per_sale, 2) AS avg_units_per_sale
FROM marts.mart_time ORDER BY sale_year, sale_month;

-- Топ-5 магазинов с наибольшей выручкой
SELECT place_by_amount, store_name, store_email, store_city, store_country, sales_amount
FROM marts.mart_stores WHERE place_by_amount <= 5 ORDER BY place_by_amount;

-- Распределение продаж по странам
SELECT store_country, sum(num_sales) AS sales, sum(sales_amount) AS country_amount
FROM marts.mart_stores GROUP BY store_country ORDER BY country_amount DESC LIMIT 20;

-- Распределение продаж по городам и странам
SELECT store_country, store_city, sum(num_sales) AS sales, sum(sales_amount) AS city_amount
FROM marts.mart_stores GROUP BY store_country, store_city ORDER BY city_amount DESC LIMIT 20;

-- Средний чек для каждого магазина
SELECT store_name, store_email, num_sales, avg_sale_amount
FROM marts.mart_stores ORDER BY avg_sale_amount DESC LIMIT 20;

-- Топ-5 поставщиков с наибольшей выручкой
SELECT place_by_amount, supplier_name, supplier_email, supplier_country, sales_amount
FROM marts.mart_suppliers WHERE place_by_amount <= 5 ORDER BY place_by_amount;

-- Средняя цена товаров от каждого поставщика
SELECT supplier_name, supplier_email, avg_product_price
FROM marts.mart_suppliers ORDER BY avg_product_price DESC LIMIT 20;

-- Распределение продаж по странам поставщиков
SELECT supplier_country, sum(num_sales) AS sales, sum(sales_amount) AS country_amount
FROM marts.mart_suppliers GROUP BY supplier_country ORDER BY country_amount DESC LIMIT 20;

-- Продукты с наивысшим рейтингом
SELECT place_rating_high, product_name, product_category, product_brand, round(avg_rating, 2) AS avg_rating, total_reviews
FROM marts.mart_quality WHERE place_rating_high <= 10 ORDER BY place_rating_high;

-- Продукты с наименьшим рейтингом
SELECT place_rating_low, product_name, product_category, product_brand, round(avg_rating, 2) AS avg_rating, total_reviews
FROM marts.mart_quality WHERE place_rating_low <= 10 ORDER BY place_rating_low;

-- Корреляция между рейтингом и объёмом продаж
SELECT any(corr_rating_units) AS corr_rating_units,
       corr(avg_rating, toFloat64(units_sold)) AS recheck_in_clickhouse
FROM marts.mart_quality;

-- Продукты с наибольшим количеством отзывов
SELECT place_by_reviews, product_name, product_category, product_brand, total_reviews, round(avg_rating, 2) AS avg_rating
FROM marts.mart_quality WHERE place_by_reviews <= 10 ORDER BY place_by_reviews;
