CREATE SCHEMA dwh;

CREATE TABLE dwh.d_customer (
    customer_key         INT PRIMARY KEY,
    customer_email       TEXT NOT NULL UNIQUE,
    customer_first_name  TEXT NOT NULL,
    customer_last_name   TEXT NOT NULL,
    customer_age         INT,
    customer_country     TEXT NOT NULL,
    customer_postal_code TEXT,
    customer_pet_type    TEXT,
    customer_pet_name    TEXT,
    customer_pet_breed   TEXT
);

CREATE TABLE dwh.d_seller (
    seller_key         INT PRIMARY KEY,
    seller_email       TEXT NOT NULL UNIQUE,
    seller_first_name  TEXT NOT NULL,
    seller_last_name   TEXT NOT NULL,
    seller_country     TEXT NOT NULL,
    seller_postal_code TEXT
);

CREATE TABLE dwh.d_store (
    store_key      INT PRIMARY KEY,
    store_email    TEXT NOT NULL UNIQUE,
    store_name     TEXT NOT NULL,
    store_location TEXT,
    store_city     TEXT NOT NULL,
    store_state    TEXT,
    store_country  TEXT NOT NULL,
    store_phone    TEXT
);

CREATE TABLE dwh.d_supplier (
    supplier_key     INT PRIMARY KEY,
    supplier_email   TEXT NOT NULL UNIQUE,
    supplier_name    TEXT NOT NULL,
    supplier_contact TEXT,
    supplier_phone   TEXT,
    supplier_address TEXT,
    supplier_city    TEXT NOT NULL,
    supplier_country TEXT NOT NULL
);

CREATE TABLE dwh.d_product (
    product_key          INT PRIMARY KEY,
    product_name         TEXT NOT NULL,
    product_category     TEXT NOT NULL,
    product_brand        TEXT NOT NULL,
    pet_category         TEXT,
    product_color        TEXT,
    product_size         TEXT,
    product_material     TEXT,
    product_weight       NUMERIC(10, 2),
    product_price        NUMERIC(10, 2),
    product_quantity     INT,
    product_rating       NUMERIC(3, 1),
    product_reviews      INT,
    product_release_date DATE,
    product_expiry_date  DATE,
    product_description  TEXT
);

CREATE TABLE dwh.d_calendar (
    date_key        INT PRIMARY KEY,
    sale_date       DATE NOT NULL UNIQUE,
    sale_year       INT NOT NULL,
    sale_quarter    INT NOT NULL,
    sale_month      INT NOT NULL,
    sale_month_text TEXT NOT NULL,
    sale_day        INT NOT NULL
);

CREATE TABLE dwh.f_sale (
    sale_key     BIGINT PRIMARY KEY,
    date_key     INT NOT NULL REFERENCES dwh.d_calendar (date_key),
    customer_key INT NOT NULL REFERENCES dwh.d_customer (customer_key),
    seller_key   INT NOT NULL REFERENCES dwh.d_seller (seller_key),
    product_key  INT NOT NULL REFERENCES dwh.d_product (product_key),
    store_key    INT NOT NULL REFERENCES dwh.d_store (store_key),
    supplier_key INT NOT NULL REFERENCES dwh.d_supplier (supplier_key),
    quantity     INT NOT NULL,
    amount       NUMERIC(10, 2) NOT NULL
);
