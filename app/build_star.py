import os
from pyspark.sql import SparkSession

PG_URL = os.environ.get("PG_URL", "jdbc:postgresql://postgres:5432/salesdb")
PG = {
    "user": os.environ.get("PG_USER", "lab"),
    "password": os.environ.get("PG_PASSWORD", "lab"),
    "driver": "org.postgresql.Driver",
}

spark = SparkSession.builder.appName("lab2-build-dwh").getOrCreate()
spark.sparkContext.setLogLevel("ERROR")

spark.read.jdbc(PG_URL, "public.mock_data", properties=PG).createOrReplaceTempView("mock_data")

keyed = spark.sql("""
    SELECT m.*,
           dense_rank() OVER (ORDER BY customer_email) AS customer_key,
           dense_rank() OVER (ORDER BY seller_email)   AS seller_key,
           dense_rank() OVER (ORDER BY store_email)    AS store_key,
           dense_rank() OVER (ORDER BY supplier_email) AS supplier_key,
           dense_rank() OVER (ORDER BY product_name, product_category, product_brand,
                                       pet_category, product_color, product_size,
                                       product_material, product_weight, product_price,
                                       product_quantity, product_rating, product_reviews,
                                       product_release_date, product_expiry_date,
                                       product_description) AS product_key,
           CAST(date_format(sale_date, 'yyyyMMdd') AS INT) AS date_key
    FROM mock_data m
""").cache()
keyed.createOrReplaceTempView("keyed")

d_customer = spark.sql("""
    SELECT DISTINCT customer_key, customer_email, customer_first_name, customer_last_name,
           customer_age, customer_country, customer_postal_code,
           customer_pet_type, customer_pet_name, customer_pet_breed
    FROM keyed
""")

d_seller = spark.sql("""
    SELECT DISTINCT seller_key, seller_email, seller_first_name, seller_last_name,
           seller_country, seller_postal_code
    FROM keyed
""")

d_store = spark.sql("""
    SELECT DISTINCT store_key, store_email, store_name, store_location, store_city,
           store_state, store_country, store_phone
    FROM keyed
""")

d_supplier = spark.sql("""
    SELECT DISTINCT supplier_key, supplier_email, supplier_name, supplier_contact,
           supplier_phone, supplier_address, supplier_city, supplier_country
    FROM keyed
""")

d_product = spark.sql("""
    SELECT DISTINCT product_key, product_name, product_category, product_brand, pet_category,
           product_color, product_size, product_material, product_weight, product_price,
           product_quantity, product_rating, product_reviews,
           product_release_date, product_expiry_date, product_description
    FROM keyed
""")

d_calendar = spark.sql("""
    SELECT DISTINCT date_key, sale_date,
           year(sale_date) AS sale_year, quarter(sale_date) AS sale_quarter,
           month(sale_date) AS sale_month, date_format(sale_date, 'MMMM') AS sale_month_text,
           dayofmonth(sale_date) AS sale_day
    FROM keyed
""")

f_sale = spark.sql("""
    SELECT CAST(row_number() OVER (ORDER BY sale_date, customer_key) AS BIGINT) AS sale_key,
           date_key, customer_key, seller_key, product_key, store_key, supplier_key,
           sale_quantity AS quantity, sale_total_price AS amount
    FROM keyed
""")


def to_postgres(df, table):
    (df.write.mode("overwrite")
       .option("truncate", "true")
       .option("cascadeTruncate", "true")
       .jdbc(PG_URL, table, properties=PG))


to_postgres(d_customer, "dwh.d_customer")
to_postgres(d_seller, "dwh.d_seller")
to_postgres(d_store, "dwh.d_store")
to_postgres(d_supplier, "dwh.d_supplier")
to_postgres(d_product, "dwh.d_product")
to_postgres(d_calendar, "dwh.d_calendar")
to_postgres(f_sale, "dwh.f_sale")

source_rows = keyed.count()
fact_rows = spark.read.jdbc(PG_URL, "dwh.f_sale", properties=PG).count()
print("mock_data rows :", source_rows)
for table in ["d_customer", "d_seller", "d_store", "d_supplier", "d_product", "d_calendar", "f_sale"]:
    print(f"dwh.{table:<11}:", spark.read.jdbc(PG_URL, f"dwh.{table}", properties=PG).count())
if fact_rows != source_rows:
    raise SystemExit(f"ERROR: f_sale {fact_rows} rows, mock_data {source_rows} rows")
print("OK: star schema is built")

spark.stop()
