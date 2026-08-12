DROP TABLE IF EXISTS iot_tracking CASCADE;
DROP TABLE IF EXISTS customs_declarations CASCADE;
DROP TABLE IF EXISTS order_details CASCADE;
DROP TABLE IF EXISTS orders_sql CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS fournisseurs CASCADE;
DROP TABLE IF EXISTS exchange_rates CASCADE;
DROP TABLE IF EXISTS tarifs_transport CASCADE;

CREATE TABLE fournisseurs (
    id_fournisseur VARCHAR(20) PRIMARY KEY,
    nom VARCHAR(100),
    pays VARCHAR(50),
    score_fiabilite NUMERIC(5,2),
    sla_jours INTEGER
);

CREATE TABLE products (
    product_id VARCHAR(20) PRIMARY KEY,
    product_name VARCHAR(150),
    category VARCHAR(80),
    unit_cost_usd NUMERIC(12,2),
    weight_kg NUMERIC(10,2)
);

CREATE TABLE exchange_rates (
    date_rate DATE PRIMARY KEY,
    rates_usd NUMERIC(12,6),
    rates_cny NUMERIC(12,6),
    rates_jpy NUMERIC(12,6),
    rates_krw NUMERIC(12,6),
    rates_twd NUMERIC(12,6)
);

CREATE TABLE orders_sql (
    order_id INTEGER PRIMARY KEY,
    order_date DATE,
    customer_id VARCHAR(20),
    supplier_id VARCHAR(20),

    FOREIGN KEY (supplier_id)
    REFERENCES fournisseurs(id_fournisseur)
);

CREATE TABLE order_details (
    order_id INTEGER,
    product_id VARCHAR(20),
    quantity INTEGER,
    line_amount NUMERIC(14,2),

    FOREIGN KEY (order_id)
    REFERENCES orders_sql(order_id),

    FOREIGN KEY (product_id)
    REFERENCES products(product_id)
);

CREATE TABLE customs_declarations (
    order_id INTEGER,
    fees_customs_duty_eur NUMERIC(12,2),
    fees_vat_eur NUMERIC(12,2),
    destination_country VARCHAR(80),
    items_item_product_id VARCHAR(20),

    FOREIGN KEY (order_id)
    REFERENCES orders_sql(order_id),

    FOREIGN KEY (items_item_product_id)
    REFERENCES products(product_id)
);

CREATE TABLE iot_tracking (
    order_id INTEGER,
    gps_lat NUMERIC(10,6),
    gps_lon NUMERIC(10,6),
    container_id VARCHAR(50),

    FOREIGN KEY (order_id)
    REFERENCES orders_sql(order_id)
);

CREATE TABLE tarifs_transport (
    cout_kg NUMERIC(10,2),
    delai INTEGER,
    transporteur VARCHAR(100)
);