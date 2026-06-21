CREATE TABLE IF NOT EXISTS address (
    address_id SERIAL PRIMARY KEY,
    street VARCHAR(250) NOT NULL,
    city_name VARCHAR(100) NOT NULL,
    country_name VARCHAR(100),
    UNIQUE (street, city_name)
);

CREATE TABLE IF NOT EXISTS customer (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(250),
    phone VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS driver_license (
    license_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customer (customer_id),
    license_num VARCHAR(50) NOT NULL UNIQUE,
    expiration_date DATE NOT NULL,
    issuing_country VARCHAR(100) NOT NULL,
    license_class VARCHAR(20) NOT NULL
);

CREATE TABLE IF NOT EXISTS car_category (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE IF NOT EXISTS car_model (
    model_id SERIAL PRIMARY KEY,
    category_id INT REFERENCES car_category (category_id),
    model_name VARCHAR(200) NOT NULL,
    brand VARCHAR(100) NOT NULL,
    daily_rate DECIMAL(10, 2) NOT NULL,
    is_automatic BOOLEAN NOT NULL,
    engine_power INT,
    seat_count INT,
    fuel_type VARCHAR(50) NOT NULL,
    UNIQUE (brand, model_name)
);

CREATE TABLE IF NOT EXISTS insurance (
    insurance_id SERIAL PRIMARY KEY,
    policy_number VARCHAR(100) NOT NULL UNIQUE,
    provider VARCHAR(150) NOT NULL,
    expiry_date DATE NOT NULL,
    coverage_type VARCHAR(250) NOT NULL,
    price DECIMAL(10, 2) NOT NULL
);

CREATE TABLE IF NOT EXISTS branch (
    branch_id SERIAL PRIMARY KEY,
    address_id INT UNIQUE REFERENCES address (address_id),
    branch_name VARCHAR(150) NOT NULL,
    phone VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS staff (
    staff_id SERIAL PRIMARY KEY,
    branch_id INT REFERENCES branch (branch_id),
    id_document_number VARCHAR(50) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    role VARCHAR(150) NOT NULL
);

CREATE TABLE IF NOT EXISTS car (
    car_id SERIAL PRIMARY KEY,
    model_id INT REFERENCES car_model (model_id),
    branch_id INT REFERENCES branch (branch_id),
    insurance_id INT REFERENCES insurance (insurance_id),
    license_plate VARCHAR(20) NOT NULL,
    color VARCHAR(50),
    year INT NOT NULL,
    mileage INT NOT NULL,
    status VARCHAR(50) NOT NULL,
    UNIQUE (license_plate, branch_id, insurance_id, mileage)
);

CREATE TABLE IF NOT EXISTS rental (
    rental_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customer (customer_id),
    car_id INT REFERENCES car (car_id),
    pickup_branch_id INT REFERENCES branch (branch_id),
    return_branch_id INT REFERENCES branch (branch_id),
    staff_id INT REFERENCES staff (staff_id),
    pickup_date DATE NOT NULL,
    agreed_return_date DATE NOT NULL,
    actual_return_date DATE,
    status VARCHAR(50) NOT NULL,
    UNIQUE (car_id, pickup_date)
);

CREATE TABLE IF NOT EXISTS payment (
    payment_id SERIAL PRIMARY KEY,
    rental_id INT REFERENCES rental (rental_id),
    amount DECIMAL(10, 2) NOT NULL,
    payment_date TIMESTAMP NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_reason VARCHAR(150) NOT NULL,
    transaction_id INT,
    UNIQUE (rental_id, payment_date)
);

CREATE TABLE IF NOT EXISTS damage_report (
    report_id SERIAL PRIMARY KEY,
    rental_id INT UNIQUE REFERENCES rental (rental_id),
    staff_id INT REFERENCES staff (staff_id),
    description TEXT NOT NULL,
    repair_cost DECIMAL(10, 2),
    paid_by VARCHAR(50) NOT NULL,
    report_date DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS address_manual_validation (
    address_id SERIAL PRIMARY KEY,
    street TEXT,
    city_name TEXT,
    country_name TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);

CREATE TABLE IF NOT EXISTS driver_license_manual_validation (
    license_id SERIAL PRIMARY KEY,
    customer_phone TEXT,
    license_num TEXT,
    expiration_date TEXT,
    issuing_country TEXT,
    license_class TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);

CREATE TABLE IF NOT EXISTS customer_manual_validation (
    customer_id SERIAL PRIMARY KEY,
    first_name TEXT,
    last_name TEXT,
    email TEXT,
    phone TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);

CREATE TABLE IF NOT EXISTS car_category_manual_validation (
    category_id SERIAL PRIMARY KEY,
    category_name TEXT,
    description TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);

CREATE TABLE IF NOT EXISTS car_model_manual_validation (
    model_id SERIAL PRIMARY KEY,
    category_name TEXT,
    model_name TEXT,
    brand TEXT,
    daily_rate TEXT,
    is_automatic TEXT,
    engine_power TEXT,
    seat_count TEXT,
    fuel_type TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);

CREATE TABLE IF NOT EXISTS insurance_manual_validation (
    insurance_id SERIAL PRIMARY KEY,
    policy_number TEXT,
    provider TEXT,
    expiry_date TEXT,
    coverage_type TEXT,
    price TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);

CREATE TABLE IF NOT EXISTS branch_manual_validation (
    branch_id SERIAL PRIMARY KEY,
    street TEXT,
    city_name TEXT,
    country_name TEXT,
    branch_name TEXT,
    phone TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);

CREATE TABLE IF NOT EXISTS staff_manual_validation (
    staff_id SERIAL PRIMARY KEY,
    branch_name TEXT,
    id_document_number TEXT,
    first_name TEXT,
    last_name TEXT,
    role TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);

CREATE TABLE IF NOT EXISTS car_manual_validation (
    car_id SERIAL PRIMARY KEY,
    model_name TEXT,
    brand TEXT,
    branch_name TEXT,
    policy_number TEXT,
    license_plate TEXT,
    color TEXT,
    year TEXT,
    mileage TEXT,
    status TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);

CREATE TABLE IF NOT EXISTS rental_manual_validation (
    rental_id SERIAL PRIMARY KEY,
    customer_license_num TEXT,
    car_license_plate TEXT,
    pickup_branch_name TEXT,
    return_branch_name TEXT,
    staff_id_document_number TEXT,
    pickup_date TEXT,
    agreed_return_date TEXT,
    actual_return_date TEXT,
    status TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);

CREATE TABLE IF NOT EXISTS payment_manual_validation (
    payment_id SERIAL PRIMARY KEY,
    customer_license_num TEXT,
    car_license_plate TEXT,
    pickup_date TEXT,
    amount TEXT,
    payment_timestamp TEXT,
    payment_method TEXT,
    payment_reason TEXT,
    transaction_id TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);

CREATE TABLE IF NOT EXISTS damage_report_manual_validation (
    report_id SERIAL PRIMARY KEY,
    customer_license_num TEXT,
    car_license_plate TEXT,
    pickup_date TEXT,
    description TEXT,
    repair_cost TEXT,
    paid_by TEXT,
    report_timestamp TEXT,
    staff_id_document_number TEXT,
    validation_note VARCHAR(20) NOT NULL DEFAULT 'new'
);