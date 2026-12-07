import os
import urllib.request

from pyspark.sql import SparkSession

PG_URL = os.environ.get("PG_URL", "jdbc:postgresql://postgres:5432/salesdb")
PG = {
    "user": os.environ.get("PG_USER", "lab"),
    "password": os.environ.get("PG_PASSWORD", "lab"),
    "driver": "org.postgresql.Driver",
}
CH_URL = os.environ.get("CH_URL", "jdbc:clickhouse://clickhouse:8123/marts")
CH_HTTP = os.environ.get("CH_HTTP", "http://clickhouse:8123/")
CH = {
    "user": os.environ.get("CH_USER", "lab"),
    "password": os.environ.get("CH_PASSWORD", "lab"),
    "driver": "com.clickhouse.jdbc.ClickHouseDriver",
}

spark = SparkSession.builder.appName("lab2-build-marts").getOrCreate()
spark.sparkContext.setLogLevel("ERROR")

for table in ["d_customer", "d_seller", "d_store", "d_supplier", "d_product", "d_calendar", "f_sale"]:
    spark.read.jdbc(PG_URL, f"dwh.{table}", properties=PG).createOrReplaceTempView(table)

spark.sql("""
    WITH cards AS (
        SELECT product_name, product_category, product_brand,
               AVG(CAST(product_rating AS DOUBLE))  AS avg_rating,
               CAST(SUM(product_reviews) AS BIGINT) AS total_reviews,
               COUNT(*)                             AS num_cards
        FROM d_product
        GROUP BY product_name, product_category, product_brand
    ), sales AS (
        SELECT p.product_name, p.product_category, p.product_brand,
               SUM(f.quantity) AS units_sold,
               COUNT(*)        AS num_sales,
               CAST(SUM(f.amount) AS DECIMAL(18, 2)) AS sales_amount
        FROM f_sale f JOIN d_product p ON f.product_key = p.product_key
        GROUP BY p.product_name, p.product_category, p.product_brand
    )
    SELECT * FROM cards JOIN sales USING (product_name, product_category, product_brand)
""").createOrReplaceTempView("product_stats")

mart_products = spark.sql("""
    SELECT row_number() OVER (ORDER BY units_sold DESC, sales_amount DESC, product_name, product_category, product_brand) AS place_by_units,
           product_name, product_category, product_brand, units_sold, num_sales, sales_amount,
           avg_rating, total_reviews, num_cards
    FROM product_stats
""")

mart_customers = spark.sql("""
    SELECT row_number() OVER (ORDER BY SUM(f.amount) DESC, c.customer_email) AS place_by_amount,
           c.customer_email, c.customer_first_name, c.customer_last_name, c.customer_country,
           COUNT(*) AS num_sales, SUM(f.quantity) AS units_sold,
           CAST(SUM(f.amount) AS DECIMAL(18, 2)) AS sales_amount,
           CAST(AVG(f.amount) AS DECIMAL(18, 2)) AS avg_sale_amount
    FROM f_sale f JOIN d_customer c ON f.customer_key = c.customer_key
    GROUP BY c.customer_email, c.customer_first_name, c.customer_last_name, c.customer_country
""")

mart_time = spark.sql("""
    WITH m AS (
        SELECT d.sale_year, d.sale_month,
               COUNT(*) AS num_sales, SUM(f.quantity) AS units_sold,
               CAST(SUM(f.amount) AS DECIMAL(18, 2)) AS sales_amount,
               CAST(AVG(f.amount) AS DECIMAL(18, 2)) AS avg_sale_amount,
               AVG(CAST(f.quantity AS DOUBLE))       AS avg_units_per_sale
        FROM f_sale f JOIN d_calendar d ON f.date_key = d.date_key
        GROUP BY d.sale_year, d.sale_month
    ), w AS (
        SELECT m.*,
               CAST(SUM(sales_amount) OVER (PARTITION BY sale_year) AS DECIMAL(18, 2)) AS year_sales_amount,
               LAG(sales_amount) OVER (ORDER BY sale_year, sale_month) AS prev_month_amount
        FROM m
    )
    SELECT sale_year, sale_month, format_string('%d-%02d', sale_year, sale_month) AS period,
           num_sales, units_sold, sales_amount, avg_sale_amount, avg_units_per_sale,
           year_sales_amount, prev_month_amount,
           CAST(sales_amount - prev_month_amount AS DECIMAL(18, 2)) AS diff_vs_prev_month,
           ROUND(CAST((sales_amount - prev_month_amount) * 100 / prev_month_amount AS DOUBLE), 2) AS pct_vs_prev_month
    FROM w
""")

mart_stores = spark.sql("""
    SELECT row_number() OVER (ORDER BY SUM(f.amount) DESC, s.store_email) AS place_by_amount,
           s.store_email, s.store_name, s.store_city, s.store_country,
           COUNT(*) AS num_sales,
           CAST(SUM(f.amount) AS DECIMAL(18, 2)) AS sales_amount,
           CAST(AVG(f.amount) AS DECIMAL(18, 2)) AS avg_sale_amount
    FROM f_sale f JOIN d_store s ON f.store_key = s.store_key
    GROUP BY s.store_email, s.store_name, s.store_city, s.store_country
""")

mart_suppliers = spark.sql("""
    SELECT row_number() OVER (ORDER BY SUM(f.amount) DESC, s.supplier_email) AS place_by_amount,
           s.supplier_email, s.supplier_name, s.supplier_city, s.supplier_country,
           COUNT(*) AS num_sales, SUM(f.quantity) AS units_sold,
           CAST(SUM(f.amount) AS DECIMAL(18, 2)) AS sales_amount,
           CAST(AVG(p.product_price) AS DECIMAL(18, 2))  AS avg_product_price
    FROM f_sale f
    JOIN d_supplier s ON f.supplier_key = s.supplier_key
    JOIN d_product p  ON f.product_key = p.product_key
    GROUP BY s.supplier_email, s.supplier_name, s.supplier_city, s.supplier_country
""")

mart_quality = spark.sql("""
    SELECT product_name, product_category, product_brand, avg_rating, total_reviews, units_sold, sales_amount,
           row_number() OVER (ORDER BY avg_rating DESC, total_reviews DESC, product_name, product_category, product_brand) AS place_rating_high,
           row_number() OVER (ORDER BY avg_rating ASC,  total_reviews DESC, product_name, product_category, product_brand) AS place_rating_low,
           row_number() OVER (ORDER BY total_reviews DESC, product_name, product_category, product_brand) AS place_by_reviews,
           corr(avg_rating, CAST(units_sold AS DOUBLE)) OVER () AS corr_rating_units
    FROM product_stats
""")


def to_clickhouse(df, table):
    request = urllib.request.Request(CH_HTTP, data=f"TRUNCATE TABLE marts.{table}".encode(),
                                     headers={"X-ClickHouse-User": CH["user"], "X-ClickHouse-Key": CH["password"]})
    urllib.request.urlopen(request).read()
    df.write.mode("append").option("isolationLevel", "NONE").jdbc(CH_URL, f"marts.{table}", properties=CH)
    print(f"marts.{table:<15}:", df.count())


to_clickhouse(mart_products, "mart_products")
to_clickhouse(mart_customers, "mart_customers")
to_clickhouse(mart_time, "mart_time")
to_clickhouse(mart_stores, "mart_stores")
to_clickhouse(mart_suppliers, "mart_suppliers")
to_clickhouse(mart_quality, "mart_quality")

print("corr(avg_rating, units_sold) =", mart_quality.first()["corr_rating_units"])
print("OK: 6 marts are written to ClickHouse")

spark.stop()
