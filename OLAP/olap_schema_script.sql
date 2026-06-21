CREATE TABLE IF NOT EXISTS dim_date (
    full_date DATE PRIMARY KEY,
    year INT NOT NULL,
    quarter INT NOT NULL,
    month INT NOT NULL,
    month_name VARCHAR(20) NOT NULL,
    day INT NOT NULL,
    calendar_month VARCHAR(7) NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_branch (
    branch_id SERIAL PRIMARY KEY,
    street VARCHAR(250) NOT NULL,
    city_name VARCHAR(100) NOT NULL,
    country_name VARCHAR(100),
    branch_name VARCHAR(150) NOT NULL,
    phone VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS dim_customer (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(250) NOT NULL,
    email VARCHAR(250),
    phone VARCHAR(50) NOT NULL,
    issuing_country VARCHAR(100) NOT NULL,
    license_expiration_date DATE NOT NULL,
    license_class VARCHAR(20) NOT NULL,
    is_valid BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_car_category (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE IF NOT EXISTS dim_car_model (
    model_id SERIAL PRIMARY KEY,
    category_id INT REFERENCES dim_car_category (category_id),
    model_name VARCHAR(350) NOT NULL UNIQUE,
    daily_rate DECIMAL(10, 2) NOT NULL,
    is_automatic BOOLEAN NOT NULL,
    engine_power INT,
    seat_count INT,
    fuel_type VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_car (
    car_id SERIAL PRIMARY KEY,
    license_plate VARCHAR(20) NOT NULL,
    model_id INT REFERENCES dim_car_model (model_id),
    branch_id INT REFERENCES dim_branch (branch_id),
    insurance_provider VARCHAR(150) NOT NULL,
    insurance_expiry_date DATE NOT NULL,
    coverage_type VARCHAR(250) NOT NULL,
    insurance_price DECIMAL(10, 2) NOT NULL,
    color VARCHAR(50),
    year INT NOT NULL,
    mileage INT NOT NULL,
    status VARCHAR(50) NOT NULL,
    is_valid BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_staff (
    staff_id SERIAL PRIMARY KEY,
    branch_id INT REFERENCES dim_branch (branch_id),
    id_document_number VARCHAR(50) NOT NULL UNIQUE,
    full_name VARCHAR(250) NOT NULL,
    role VARCHAR(150) NOT NULL
);

CREATE TABLE IF NOT EXISTS fact_rental (
    rental_id SERIAL PRIMARY KEY,
    oltp_rental_id INT NOT NULL UNIQUE,
    customer_id INT REFERENCES dim_customer (customer_id),
    car_id INT REFERENCES dim_car (car_id),
    pickup_branch_id INT REFERENCES dim_branch (branch_id),
    return_branch_id INT REFERENCES dim_branch (branch_id),
    staff_id INT REFERENCES dim_staff (staff_id),
    pickup_date DATE REFERENCES dim_date (full_date),
    return_date DATE REFERENCES dim_date (full_date),
    rental_days INT,
    total_cost DECIMAL(10, 2)
);

CREATE TABLE IF NOT EXISTS fact_payment (
    payment_id SERIAL PRIMARY KEY,
    rental_id INT REFERENCES fact_rental (rental_id),
    payment_date DATE REFERENCES dim_date (full_date),
    amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_reason VARCHAR(150) NOT NULL,
    transaction_id INT
);

CREATE TABLE IF NOT EXISTS fact_damage_report (
    report_id SERIAL PRIMARY KEY,
    rental_id INT UNIQUE REFERENCES fact_rental (rental_id),
    staff_id INT REFERENCES dim_staff (staff_id),
    report_date DATE REFERENCES dim_date (full_date),
    description TEXT NOT NULL,
    repair_cost DECIMAL(10, 2),
    paid_by VARCHAR(50) NOT NULL
);