CREATE TABLE IF NOT EXISTS marts.mart_products (
    place_by_units Int32,
    product_name     String,
    product_category String,
    product_brand    String,
    units_sold     Int64,
    num_sales      Int64,
    sales_amount   Decimal(18, 2),
    avg_rating     Float64,
    total_reviews  Int64,
    num_cards      Int64
) ENGINE = MergeTree ORDER BY place_by_units;

CREATE TABLE IF NOT EXISTS marts.mart_customers (
    place_by_amount Int32,
    customer_email      String,
    customer_first_name String,
    customer_last_name  String,
    customer_country    String,
    num_sales       Int64,
    units_sold      Int64,
    sales_amount    Decimal(18, 2),
    avg_sale_amount Decimal(18, 2)
) ENGINE = MergeTree ORDER BY place_by_amount;

CREATE TABLE IF NOT EXISTS marts.mart_time (
    sale_year           Int32,
    sale_month          Int32,
    period              String,
    num_sales           Int64,
    units_sold          Int64,
    sales_amount        Decimal(18, 2),
    avg_sale_amount     Decimal(18, 2),
    avg_units_per_sale  Float64,
    year_sales_amount   Decimal(18, 2),
    prev_month_amount   Nullable(Decimal(18, 2)),
    diff_vs_prev_month  Nullable(Decimal(18, 2)),
    pct_vs_prev_month   Nullable(Float64)
) ENGINE = MergeTree ORDER BY (sale_year, sale_month);

CREATE TABLE IF NOT EXISTS marts.mart_stores (
    place_by_amount Int32,
    store_email     String,
    store_name      String,
    store_city      String,
    store_country   String,
    num_sales       Int64,
    sales_amount    Decimal(18, 2),
    avg_sale_amount Decimal(18, 2)
) ENGINE = MergeTree ORDER BY place_by_amount;

CREATE TABLE IF NOT EXISTS marts.mart_suppliers (
    place_by_amount   Int32,
    supplier_email    String,
    supplier_name     String,
    supplier_city     String,
    supplier_country  String,
    num_sales         Int64,
    units_sold        Int64,
    sales_amount      Decimal(18, 2),
    avg_product_price Decimal(18, 2)
) ENGINE = MergeTree ORDER BY place_by_amount;

CREATE TABLE IF NOT EXISTS marts.mart_quality (
    product_name      String,
    product_category  String,
    product_brand     String,
    avg_rating        Float64,
    total_reviews     Int64,
    units_sold        Int64,
    sales_amount      Decimal(18, 2),
    place_rating_high Int32,
    place_rating_low  Int32,
    place_by_reviews  Int32,
    corr_rating_units Float64
) ENGINE = MergeTree ORDER BY (product_category, product_name, product_brand);
