-- Validation functions

CREATE OR REPLACE FUNCTION is_valid_text(s TEXT) RETURNS BOOLEAN AS $$
BEGIN
    IF s IS NULL OR length(trim(s)) <= 0 THEN RETURN FALSE; END IF;
    IF s ~* '(N/A|NULL|UNKNOWN|INVALID)' THEN RETURN FALSE; END IF;
    IF s !~ '^[A-Za-z0-9 +\-/#@*.]+$' THEN RETURN FALSE; END IF;
    RETURN TRUE;
END $$ LANGUAGE plpgsql;
 
CREATE OR REPLACE FUNCTION is_valid_date(s TEXT) RETURNS BOOLEAN AS $$
BEGIN
    IF s IS NULL OR s = '' THEN RETURN FALSE; END IF;
    IF s ~ '^\d{4}-\d{2}-\d{2}$' THEN
        PERFORM s::DATE; RETURN TRUE;
    END IF;
    IF s ~ '^\d{1,2}/\d{1,2}/\d{4}$' THEN
        PERFORM to_date(s, 'MM/DD/YYYY'); RETURN TRUE;
    END IF;
    RETURN FALSE;
EXCEPTION WHEN OTHERS THEN RETURN FALSE;
END $$ LANGUAGE plpgsql;
 
CREATE OR REPLACE FUNCTION is_valid_timestamp(s TEXT) RETURNS BOOLEAN AS $$
BEGIN
    IF s IS NULL OR s = '' THEN RETURN FALSE; END IF;
    IF s ~ '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$' THEN
        PERFORM s::TIMESTAMP; RETURN TRUE;
    END IF;
    IF s ~ '^\d{1,2}/\d{1,2}/\d{4}$' THEN
        PERFORM to_timestamp(s, 'MM/DD/YYYY'); RETURN TRUE;
    END IF;
    RETURN FALSE;
EXCEPTION WHEN OTHERS THEN RETURN FALSE;
END $$ LANGUAGE plpgsql;
 
CREATE OR REPLACE FUNCTION is_valid_decimal(s TEXT) RETURNS BOOLEAN AS $$
BEGIN
    IF s IS NULL OR s = '' OR s !~ '^\d+(\.\d+)?$' THEN RETURN FALSE; END IF;
    RETURN s::DECIMAL > 0;
EXCEPTION WHEN OTHERS THEN RETURN FALSE;
END $$ LANGUAGE plpgsql;
 
CREATE OR REPLACE FUNCTION is_valid_int(s TEXT) RETURNS BOOLEAN AS $$
BEGIN
    IF s IS NULL OR s = '' OR s !~ '^\d+$' THEN RETURN FALSE; END IF;
    RETURN TRUE;
EXCEPTION WHEN OTHERS THEN RETURN FALSE;
END $$ LANGUAGE plpgsql;
 
CREATE OR REPLACE FUNCTION is_valid_phone(s TEXT) RETURNS BOOLEAN AS $$
BEGIN
    IF s IS NULL OR s = '' THEN RETURN FALSE; END IF;
    RETURN s ~ '^\+?[0-9]{7,}$';
END $$ LANGUAGE plpgsql;

-- Safe cast helpers: return NULL instead of raising on bad input.

CREATE OR REPLACE FUNCTION to_int_safe(s TEXT) RETURNS INT AS $$
BEGIN
    IF s IS NULL OR s !~ '^\d+$' THEN RETURN NULL; END IF;
    RETURN s::INT;
EXCEPTION WHEN OTHERS THEN RETURN NULL;
END $$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION to_decimal_safe(s TEXT) RETURNS DECIMAL(10,2) AS $$
BEGIN
    IF s IS NULL OR s !~ '^\d+(\.\d+)?$' THEN RETURN NULL; END IF;
    RETURN s::DECIMAL(10,2);
EXCEPTION WHEN OTHERS THEN RETURN NULL;
END $$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION to_date_safe(s TEXT) RETURNS DATE AS $$
BEGIN
    IF s IS NULL OR s = '' THEN RETURN NULL; END IF;
    IF s ~ '^\d{4}-\d{2}-\d{2}$' THEN RETURN s::DATE; END IF;
    IF s ~ '^\d{1,2}/\d{1,2}/\d{4}$' THEN RETURN to_date(s, 'MM/DD/YYYY'); END IF;
    RETURN NULL;
EXCEPTION WHEN OTHERS THEN RETURN NULL;
END $$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION to_timestamp_safe(s TEXT) RETURNS TIMESTAMP AS $$
BEGIN
    IF s IS NULL OR s = '' THEN RETURN NULL; END IF;
    IF s ~ '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$' THEN RETURN s::TIMESTAMP; END IF;
    IF s ~ '^\d{4}-\d{2}-\d{2}$' THEN RETURN s::TIMESTAMP; END IF;
    IF s ~ '^\d{1,2}/\d{1,2}/\d{4}$' THEN RETURN to_timestamp(s, 'MM/DD/YYYY'); END IF;
    RETURN NULL;
EXCEPTION WHEN OTHERS THEN RETURN NULL;
END $$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION to_bool_safe(s TEXT) RETURNS BOOLEAN AS $$
BEGIN
    IF s IS NULL THEN RETURN NULL; END IF;
    IF lower(s) IN ('true','t','yes','y','1')  THEN RETURN TRUE;  END IF;
    IF lower(s) IN ('false','f','no','n','0') THEN RETURN FALSE; END IF;
    RETURN NULL;
EXCEPTION WHEN OTHERS THEN RETURN NULL;
END $$ LANGUAGE plpgsql;

-- Load data from csv

CREATE TEMP TABLE IF NOT EXISTS tmp_locations (
    street TEXT, city_name TEXT, country_name TEXT,
    branch_name TEXT, phone TEXT
);
 
CREATE TEMP TABLE IF NOT EXISTS tmp_people (
    record_type TEXT, first_name TEXT, last_name TEXT, email TEXT, phone TEXT,
    license_num TEXT, expiration_date TEXT, issuing_country TEXT, license_class TEXT,
    branch_name TEXT, role TEXT, id_document_number TEXT
);
 
CREATE TEMP TABLE IF NOT EXISTS tmp_car (
    record_type TEXT, category_name TEXT, description TEXT,
    brand TEXT, model_name TEXT, daily_rate TEXT, is_automatic TEXT,
    engine_power TEXT, seat_count TEXT, fuel_type TEXT,
    policy_number TEXT, provider TEXT, expiry_date TEXT,
    coverage_type TEXT, insurance_price TEXT,
    license_plate TEXT, color TEXT, year TEXT,
    mileage TEXT, status TEXT, branch_name TEXT
);
 
CREATE TEMP TABLE IF NOT EXISTS tmp_rentals (
    customer_license_num TEXT, car_license_plate TEXT,
    pickup_branch_name TEXT, return_branch_name TEXT,
    staff_id_document_number TEXT,
    pickup_date TEXT, agreed_return_date TEXT,
    actual_return_date TEXT, status TEXT
);
 
CREATE TEMP TABLE IF NOT EXISTS tmp_financials (
    record_type TEXT, customer_license_num TEXT, car_license_plate TEXT,
    pickup_date TEXT, amount TEXT, payment_timestamp TEXT,
    payment_method TEXT, payment_reason TEXT, transaction_id TEXT,
    description TEXT, repair_cost TEXT, paid_by TEXT,
    report_timestamp TEXT, staff_id_document_number TEXT
);

TRUNCATE tmp_locations, tmp_people, tmp_car, tmp_rentals, tmp_financials;
 
COPY tmp_locations FROM 'C:\Program Files\PostgreSQL\18\data\course_work_files\locations.csv' WITH (FORMAT csv, HEADER true, NULL '');
COPY tmp_people FROM 'C:\Program Files\PostgreSQL\18\data\course_work_files\people.csv' WITH (FORMAT csv, HEADER true, NULL '');
COPY tmp_car FROM 'C:\Program Files\PostgreSQL\18\data\course_work_files\car.csv' WITH (FORMAT csv, HEADER true, NULL '');
COPY tmp_rentals FROM 'C:\Program Files\PostgreSQL\18\data\course_work_files\rentals.csv' WITH (FORMAT csv, HEADER true, NULL '');
COPY tmp_financials FROM 'C:\Program Files\PostgreSQL\18\data\course_work_files\financials.csv' WITH (FORMAT csv, HEADER true, NULL '');

-- Delete csv duplicates

DELETE FROM tmp_locations t
WHERE ctid <> (SELECT min(ctid) FROM tmp_locations t2
               WHERE COALESCE(t2.street,'') = COALESCE(t.street,'')
                 AND COALESCE(t2.city_name,'') = COALESCE(t.city_name,'')
                 AND COALESCE(t2.country_name,'') = COALESCE(t.country_name,'')
                 AND COALESCE(t2.branch_name,'') = COALESCE(t.branch_name,'')
                 AND COALESCE(t2.phone,'') = COALESCE(t.phone,''));
 
DELETE FROM tmp_people t
WHERE ctid <> (SELECT min(ctid) FROM tmp_people t2
               WHERE COALESCE(t2.record_type,'') = COALESCE(t.record_type,'')
                 AND COALESCE(t2.first_name,'') = COALESCE(t.first_name,'')
                 AND COALESCE(t2.last_name,'') = COALESCE(t.last_name,'')
                 AND COALESCE(t2.phone,'') = COALESCE(t.phone,'')
                 AND COALESCE(t2.license_num,'') = COALESCE(t.license_num,'')
                 AND COALESCE(t2.id_document_number,'') = COALESCE(t.id_document_number,''));
 
DELETE FROM tmp_car t
WHERE ctid <> (SELECT min(ctid) FROM tmp_car t2
               WHERE COALESCE(t2.record_type,'') = COALESCE(t.record_type,'')
                 AND COALESCE(t2.category_name,'') = COALESCE(t.category_name,'')
                 AND COALESCE(t2.brand,'') = COALESCE(t.brand,'')
                 AND COALESCE(t2.model_name,'') = COALESCE(t.model_name,'')
                 AND COALESCE(t2.policy_number,'') = COALESCE(t.policy_number,'')
                 AND COALESCE(t2.license_plate,'') = COALESCE(t.license_plate,'')
                 AND COALESCE(t2.branch_name,'') = COALESCE(t.branch_name,'')
                 AND COALESCE(t2.mileage,'') = COALESCE(t.mileage,''));
 
DELETE FROM tmp_rentals t
WHERE ctid <> (SELECT min(ctid) FROM tmp_rentals t2
               WHERE COALESCE(t2.customer_license_num,'') = COALESCE(t.customer_license_num,'')
                 AND COALESCE(t2.car_license_plate,'') = COALESCE(t.car_license_plate,'')
                 AND COALESCE(t2.pickup_date,'') = COALESCE(t.pickup_date,'')
                 AND COALESCE(t2.status,'') = COALESCE(t.status,'')
                 AND COALESCE(t2.pickup_branch_name,'') = COALESCE(t.pickup_branch_name,''));
 
DELETE FROM tmp_financials t
WHERE ctid <> (SELECT min(ctid) FROM tmp_financials t2
               WHERE COALESCE(t2.record_type,'') = COALESCE(t.record_type,'')
                 AND COALESCE(t2.car_license_plate,'') = COALESCE(t.car_license_plate,'')
                 AND COALESCE(t2.pickup_date,'') = COALESCE(t.pickup_date,'')
                 AND COALESCE(t2.payment_timestamp,'') = COALESCE(t.payment_timestamp,'')
                 AND COALESCE(t2.report_timestamp,'') = COALESCE(t.report_timestamp,''));

-- Load data in validation tables

INSERT INTO address_manual_validation (street, city_name, country_name)
SELECT street, city_name, country_name FROM tmp_locations;

INSERT INTO branch_manual_validation (street, city_name, country_name, branch_name, phone)
SELECT street, city_name, country_name, branch_name, phone FROM tmp_locations;

INSERT INTO customer_manual_validation (first_name, last_name, email, phone)
SELECT first_name, last_name, email, phone
FROM tmp_people WHERE record_type = 'customer';

INSERT INTO driver_license_manual_validation (customer_phone, license_num, expiration_date, issuing_country, license_class)
SELECT phone, license_num, expiration_date, issuing_country, license_class
FROM tmp_people WHERE record_type = 'customer';

INSERT INTO staff_manual_validation (branch_name, id_document_number, first_name, last_name, role)
SELECT branch_name, id_document_number, first_name, last_name, role
FROM tmp_people WHERE record_type = 'staff';

INSERT INTO car_category_manual_validation (category_name, description)
SELECT category_name, description FROM tmp_car WHERE record_type = 'category';

INSERT INTO car_model_manual_validation (category_name, model_name, brand, daily_rate, is_automatic, engine_power, seat_count, fuel_type)
SELECT category_name, model_name, brand, daily_rate, is_automatic, engine_power, seat_count, fuel_type
FROM tmp_car WHERE record_type = 'model';

INSERT INTO insurance_manual_validation (policy_number, provider, expiry_date, coverage_type, price)
SELECT policy_number, provider, expiry_date, coverage_type, insurance_price
FROM tmp_car WHERE record_type = 'car';

INSERT INTO car_manual_validation (model_name, brand, branch_name, policy_number, license_plate, color, year, mileage, status)
SELECT model_name, brand, branch_name, policy_number, license_plate, color, year, mileage, status
FROM tmp_car WHERE record_type = 'car';

INSERT INTO rental_manual_validation (customer_license_num, car_license_plate, pickup_branch_name, return_branch_name, staff_id_document_number, pickup_date, agreed_return_date, actual_return_date, status)
SELECT customer_license_num, car_license_plate, pickup_branch_name, return_branch_name,
    staff_id_document_number, pickup_date, agreed_return_date, actual_return_date, status
FROM tmp_rentals;

INSERT INTO payment_manual_validation (customer_license_num, car_license_plate, pickup_date, amount, payment_timestamp, payment_method, payment_reason, transaction_id)
SELECT customer_license_num, car_license_plate, pickup_date,
    amount, payment_timestamp, payment_method, payment_reason, transaction_id
FROM tmp_financials WHERE record_type = 'payment';

INSERT INTO damage_report_manual_validation (customer_license_num, car_license_plate, pickup_date, description, repair_cost, paid_by, report_timestamp, staff_id_document_number)
SELECT customer_license_num, car_license_plate, pickup_date,
    description, repair_cost, paid_by, report_timestamp, staff_id_document_number
FROM tmp_financials WHERE record_type = 'damage';

-- Delete already exist data

DELETE FROM address_manual_validation v
WHERE EXISTS (SELECT 1 FROM address a
              WHERE a.street = COALESCE(v.street,'')
                AND a.city_name = COALESCE(v.city_name,'')
                AND COALESCE(a.country_name,'') = COALESCE(v.country_name,''));

DELETE FROM branch_manual_validation v
WHERE EXISTS (SELECT 1 FROM branch b
              WHERE b.phone = COALESCE(v.phone,'')
                AND b.branch_name = COALESCE(v.branch_name,''));

DELETE FROM customer_manual_validation v
WHERE EXISTS (SELECT 1 FROM customer c
              WHERE c.phone = COALESCE(v.phone,'')
                AND c.first_name = COALESCE(v.first_name,'')
                AND c.last_name = COALESCE(v.last_name,'')
                AND COALESCE(c.email,'') = COALESCE(v.email,''));

DELETE FROM driver_license_manual_validation v
WHERE is_valid_text(v.license_num)
  AND EXISTS (SELECT 1 FROM driver_license d
              WHERE d.license_num = COALESCE(v.license_num,'')
                AND d.expiration_date = to_date_safe(v.expiration_date)
                AND d.issuing_country = COALESCE(v.issuing_country,'')
                AND d.license_class = COALESCE(v.license_class,''));

DELETE FROM staff_manual_validation v
WHERE EXISTS (SELECT 1 FROM staff s
              WHERE s.id_document_number = COALESCE(v.id_document_number,'')
                AND s.first_name = COALESCE(v.first_name,'')
                AND s.last_name = COALESCE(v.last_name,'')
                AND s.role = COALESCE(v.role,''));

DELETE FROM car_category_manual_validation v
WHERE EXISTS (SELECT 1 FROM car_category vc
              WHERE vc.category_name = COALESCE(v.category_name,'')
                AND COALESCE(vc.description,'') = COALESCE(v.description,''));

DELETE FROM car_model_manual_validation v
WHERE EXISTS (SELECT 1 FROM car_model vm
              WHERE vm.brand = COALESCE(v.brand,'')
                AND vm.model_name = COALESCE(v.model_name,'')
                AND vm.fuel_type = COALESCE(v.fuel_type,'')
                AND vm.daily_rate = to_decimal_safe(v.daily_rate)
                AND vm.is_automatic = to_bool_safe(v.is_automatic));

DELETE FROM insurance_manual_validation v
WHERE EXISTS (SELECT 1 FROM insurance i
              WHERE i.policy_number = COALESCE(v.policy_number,'')
                AND i.provider = COALESCE(v.provider,'')
                AND i.coverage_type = COALESCE(v.coverage_type,'')
                AND i.expiry_date = to_date_safe(v.expiry_date)
                AND i.price = to_decimal_safe(v.price));

DELETE FROM car_manual_validation v
WHERE EXISTS (SELECT 1 FROM car c
              JOIN branch b ON b.branch_id = c.branch_id
              JOIN insurance i ON i.insurance_id = c.insurance_id
              WHERE c.license_plate = COALESCE(v.license_plate,'')
                AND b.branch_name = COALESCE(v.branch_name,'')
                AND i.policy_number = COALESCE(v.policy_number,'')
                AND c.mileage = to_int_safe(v.mileage)
                AND c.status = COALESCE(v.status,'')
                AND COALESCE(c.color,'') = COALESCE(v.color,''));

DELETE FROM rental_manual_validation v
WHERE EXISTS (SELECT 1 FROM rental r
              JOIN car c ON c.car_id = r.car_id
              JOIN driver_license d ON d.license_num = COALESCE(v.customer_license_num,'')
              JOIN customer cu ON cu.customer_id = d.customer_id
              WHERE c.license_plate = COALESCE(v.car_license_plate,'')
                AND r.customer_id = cu.customer_id
                AND r.pickup_date = to_date_safe(v.pickup_date)
                AND r.status = COALESCE(v.status,''));

DELETE FROM payment_manual_validation v
WHERE EXISTS (SELECT 1 FROM payment p
              JOIN rental r ON r.rental_id = p.rental_id
              JOIN car c ON c.car_id = r.car_id
              WHERE c.license_plate = COALESCE(v.car_license_plate,'')
                AND r.pickup_date = to_date_safe(v.pickup_date)
                AND p.payment_date = to_timestamp_safe(v.payment_timestamp)
                AND p.payment_method = COALESCE(v.payment_method,'')
                AND p.payment_reason = COALESCE(v.payment_reason,''));

DELETE FROM damage_report_manual_validation v
WHERE EXISTS (SELECT 1 FROM damage_report dr
              JOIN rental r ON r.rental_id = dr.rental_id
              JOIN car c ON c.car_id = r.car_id
              WHERE c.license_plate = COALESCE(v.car_license_plate,'')
                AND r.pickup_date = to_date_safe(v.pickup_date)
                AND dr.report_date = to_timestamp_safe(v.report_timestamp)::DATE
                AND dr.description = COALESCE(v.description,'')
                AND dr.paid_by = COALESCE(v.paid_by,''));

DELETE FROM address_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM address_manual_validation v2
               WHERE COALESCE(v2.street,'') = COALESCE(v.street,'')
                 AND COALESCE(v2.city_name,'') = COALESCE(v.city_name,'')
                 AND COALESCE(v2.country_name,'') = COALESCE(v.country_name,''));

DELETE FROM branch_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM branch_manual_validation v2
               WHERE COALESCE(v2.street,'') = COALESCE(v.street,'')
                 AND COALESCE(v2.city_name,'') = COALESCE(v.city_name,'')
                 AND COALESCE(v2.country_name,'') = COALESCE(v.country_name,'')
                 AND COALESCE(v2.branch_name,'') = COALESCE(v.branch_name,'')
                 AND COALESCE(v2.phone,'') = COALESCE(v.phone,''));

DELETE FROM customer_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM customer_manual_validation v2
               WHERE COALESCE(v2.first_name,'') = COALESCE(v.first_name,'')
                 AND COALESCE(v2.last_name,'') = COALESCE(v.last_name,'')
                 AND COALESCE(v2.email,'') = COALESCE(v.email,'')
                 AND COALESCE(v2.phone,'') = COALESCE(v.phone,''));

DELETE FROM driver_license_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM driver_license_manual_validation v2
               WHERE COALESCE(v2.customer_phone,'') = COALESCE(v.customer_phone,'')
                 AND COALESCE(v2.license_num,'') = COALESCE(v.license_num,'')
                 AND COALESCE(v2.expiration_date,'') = COALESCE(v.expiration_date,'')
                 AND COALESCE(v2.issuing_country,'') = COALESCE(v.issuing_country,'')
                 AND COALESCE(v2.license_class,'') = COALESCE(v.license_class,''));

DELETE FROM staff_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM staff_manual_validation v2
               WHERE COALESCE(v2.branch_name,'') = COALESCE(v.branch_name,'')
                 AND COALESCE(v2.id_document_number,'') = COALESCE(v.id_document_number,'')
                 AND COALESCE(v2.first_name,'') = COALESCE(v.first_name,'')
                 AND COALESCE(v2.last_name,'') = COALESCE(v.last_name,'')
                 AND COALESCE(v2.role,'') = COALESCE(v.role,''));

DELETE FROM car_category_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM car_category_manual_validation v2
               WHERE COALESCE(v2.category_name,'') = COALESCE(v.category_name,'')
                 AND COALESCE(v2.description,'') = COALESCE(v.description,''));

DELETE FROM car_model_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM car_model_manual_validation v2
               WHERE COALESCE(v2.category_name,'') = COALESCE(v.category_name,'')
                 AND COALESCE(v2.model_name,'') = COALESCE(v.model_name,'')
                 AND COALESCE(v2.brand,'') = COALESCE(v.brand,'')
                 AND COALESCE(v2.daily_rate,'') = COALESCE(v.daily_rate,'')
                 AND COALESCE(v2.is_automatic,'') = COALESCE(v.is_automatic,'')
                 AND COALESCE(v2.fuel_type,'') = COALESCE(v.fuel_type,''));

DELETE FROM insurance_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM insurance_manual_validation v2
               WHERE COALESCE(v2.policy_number,'') = COALESCE(v.policy_number,'')
                 AND COALESCE(v2.provider,'') = COALESCE(v.provider,'')
                 AND COALESCE(v2.expiry_date,'') = COALESCE(v.expiry_date,'')
                 AND COALESCE(v2.coverage_type,'') = COALESCE(v.coverage_type,'')
                 AND COALESCE(v2.price,'') = COALESCE(v.price,''));

DELETE FROM car_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM car_manual_validation v2
               WHERE COALESCE(v2.license_plate,'') = COALESCE(v.license_plate,'')
                 AND COALESCE(v2.model_name,'') = COALESCE(v.model_name,'')
                 AND COALESCE(v2.brand,'') = COALESCE(v.brand,'')
                 AND COALESCE(v2.branch_name,'') = COALESCE(v.branch_name,'')
                 AND COALESCE(v2.policy_number,'') = COALESCE(v.policy_number,'')
                 AND COALESCE(v2.color,'') = COALESCE(v.color,'')
                 AND COALESCE(v2.year,'') = COALESCE(v.year,'')
                 AND COALESCE(v2.mileage,'') = COALESCE(v.mileage,'')
                 AND COALESCE(v2.status,'') = COALESCE(v.status,''));

DELETE FROM rental_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM rental_manual_validation v2
               WHERE COALESCE(v2.customer_license_num,'') = COALESCE(v.customer_license_num,'')
                 AND COALESCE(v2.car_license_plate,'') = COALESCE(v.car_license_plate,'')
                 AND COALESCE(v2.pickup_date,'') = COALESCE(v.pickup_date,'')
                 AND COALESCE(v2.agreed_return_date,'') = COALESCE(v.agreed_return_date,'')
                 AND COALESCE(v2.actual_return_date,'') = COALESCE(v.actual_return_date,'')
                 AND COALESCE(v2.pickup_branch_name,'') = COALESCE(v.pickup_branch_name,'')
                 AND COALESCE(v2.return_branch_name,'') = COALESCE(v.return_branch_name,'')
                 AND COALESCE(v2.staff_id_document_number,'') = COALESCE(v.staff_id_document_number,'')
                 AND COALESCE(v2.status,'') = COALESCE(v.status,''));

DELETE FROM payment_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM payment_manual_validation v2
               WHERE COALESCE(v2.car_license_plate,'') = COALESCE(v.car_license_plate,'')
                 AND COALESCE(v2.pickup_date,'') = COALESCE(v.pickup_date,'')
                 AND COALESCE(v2.payment_timestamp,'') = COALESCE(v.payment_timestamp,'')
                 AND COALESCE(v2.amount,'') = COALESCE(v.amount,'')
                 AND COALESCE(v2.payment_method,'') = COALESCE(v.payment_method,'')
                 AND COALESCE(v2.payment_reason,'') = COALESCE(v.payment_reason,'')
                 AND COALESCE(v2.transaction_id,'') = COALESCE(v.transaction_id,'')
                 AND COALESCE(v2.customer_license_num,'') = COALESCE(v.customer_license_num,''));

DELETE FROM damage_report_manual_validation v
WHERE ctid <> (SELECT min(ctid) FROM damage_report_manual_validation v2
               WHERE COALESCE(v2.car_license_plate,'') = COALESCE(v.car_license_plate,'')
                 AND COALESCE(v2.pickup_date,'') = COALESCE(v.pickup_date,'')
                 AND COALESCE(v2.report_timestamp,'') = COALESCE(v.report_timestamp,'')
                 AND COALESCE(v2.description,'') = COALESCE(v.description,'')
                 AND COALESCE(v2.repair_cost,'') = COALESCE(v.repair_cost,'')
                 AND COALESCE(v2.paid_by,'') = COALESCE(v.paid_by,'')
                 AND COALESCE(v2.staff_id_document_number,'') = COALESCE(v.staff_id_document_number,'')
                 AND COALESCE(v2.customer_license_num,'') = COALESCE(v.customer_license_num,''));

-- Validation

UPDATE address_manual_validation SET validation_note =
    CASE WHEN NOT (is_valid_text(street) AND is_valid_text(city_name)) THEN 'incomplete data'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO address (street, city_name, country_name)
SELECT street, city_name, country_name
FROM address_manual_validation WHERE validation_note = 'correct data'
ON CONFLICT (street, city_name) DO NOTHING;

DELETE FROM address_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM address a
              WHERE a.street = address_manual_validation.street
                AND a.city_name = address_manual_validation.city_name
                AND COALESCE(a.country_name,'') = COALESCE(address_manual_validation.country_name,''));

UPDATE address_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';
 
UPDATE customer_manual_validation SET validation_note =
    CASE WHEN NOT (is_valid_text(first_name) AND is_valid_text(last_name)
                   AND is_valid_phone(phone)) THEN 'incomplete data'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO customer (first_name, last_name, email, phone)
SELECT first_name, last_name, email, phone
FROM customer_manual_validation WHERE validation_note = 'correct data'
ON CONFLICT (phone) DO NOTHING;

DELETE FROM customer_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM customer c
              WHERE c.phone = customer_manual_validation.phone
                AND c.first_name = customer_manual_validation.first_name
                AND c.last_name = customer_manual_validation.last_name
                AND COALESCE(c.email,'') = COALESCE(customer_manual_validation.email,''));

UPDATE customer_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';
 
UPDATE car_category_manual_validation SET validation_note =
    CASE WHEN NOT is_valid_text(category_name) THEN 'incomplete data'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO car_category (category_name, description)
SELECT category_name, description
FROM car_category_manual_validation WHERE validation_note = 'correct data'
ON CONFLICT (category_name) DO NOTHING;

DELETE FROM car_category_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM car_category vc
              WHERE vc.category_name = car_category_manual_validation.category_name
                AND COALESCE(vc.description,'') = COALESCE(car_category_manual_validation.description,''));

UPDATE car_category_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';
 
UPDATE insurance_manual_validation SET validation_note =
    CASE WHEN NOT is_valid_text(policy_number)
              OR NOT is_valid_text(provider)
              OR NOT is_valid_text(coverage_type)
              OR NOT is_valid_decimal(price)
              OR NOT is_valid_date(expiry_date) THEN 'incomplete data'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO insurance (policy_number, provider, expiry_date, coverage_type, price)
SELECT policy_number, provider, to_date_safe(expiry_date), coverage_type, to_decimal_safe(price)
FROM insurance_manual_validation WHERE validation_note = 'correct data'
ON CONFLICT (policy_number) DO NOTHING;

DELETE FROM insurance_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM insurance i
              WHERE i.policy_number = insurance_manual_validation.policy_number
                AND i.provider = insurance_manual_validation.provider
                AND i.coverage_type = insurance_manual_validation.coverage_type
                AND i.expiry_date = to_date_safe(insurance_manual_validation.expiry_date)
                AND i.price = to_decimal_safe(insurance_manual_validation.price));

UPDATE insurance_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';
 
UPDATE driver_license_manual_validation SET validation_note =
    CASE WHEN NOT is_valid_text(license_num)
              OR NOT is_valid_text(customer_phone)
              OR NOT is_valid_text(issuing_country)
              OR NOT is_valid_text(license_class)
              OR NOT is_valid_date(expiration_date) THEN 'incomplete data'
         WHEN NOT EXISTS (SELECT 1 FROM customer c WHERE c.phone = driver_license_manual_validation.customer_phone) THEN 'no_fk(s)'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO driver_license (customer_id, license_num, expiration_date, issuing_country, license_class)
SELECT c.customer_id, v.license_num, to_date_safe(v.expiration_date), v.issuing_country, v.license_class
FROM driver_license_manual_validation v
JOIN customer c ON c.phone = v.customer_phone
WHERE v.validation_note = 'correct data'
ON CONFLICT (license_num) DO NOTHING;

DELETE FROM driver_license_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM driver_license d
              WHERE d.license_num = driver_license_manual_validation.license_num
                AND d.expiration_date = to_date_safe(driver_license_manual_validation.expiration_date)
                AND d.issuing_country = driver_license_manual_validation.issuing_country
                AND d.license_class = driver_license_manual_validation.license_class);

UPDATE driver_license_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';
 
UPDATE branch_manual_validation SET validation_note =
    CASE WHEN NOT (is_valid_text(street) AND is_valid_text(city_name)
                   AND is_valid_text(branch_name)
                   AND is_valid_phone(phone)) THEN 'incomplete data'
         WHEN NOT EXISTS (SELECT 1 FROM address a
                          WHERE a.street = branch_manual_validation.street
                            AND a.city_name = branch_manual_validation.city_name) THEN 'no_fk(s)'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO branch (address_id, branch_name, phone)
SELECT a.address_id, v.branch_name, v.phone
FROM branch_manual_validation v
JOIN address a ON a.street = v.street AND a.city_name = v.city_name
WHERE v.validation_note = 'correct data'
ON CONFLICT (phone) DO NOTHING;

DELETE FROM branch_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM branch b
              WHERE b.phone = branch_manual_validation.phone
                AND b.branch_name = branch_manual_validation.branch_name);

UPDATE branch_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';
 
UPDATE car_model_manual_validation SET validation_note =
    CASE WHEN NOT (is_valid_text(model_name) AND is_valid_text(brand)
                   AND is_valid_decimal(daily_rate)
                   AND is_valid_text(is_automatic)
                   AND lower(is_automatic) IN ('true','false')
                   AND is_valid_text(fuel_type)) THEN 'incomplete data'
         WHEN NOT EXISTS (SELECT 1 FROM car_category vc
                          WHERE vc.category_name = car_model_manual_validation.category_name) THEN 'no_fk(s)'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO car_model (category_id, model_name, brand, daily_rate, is_automatic, engine_power, seat_count, fuel_type)
SELECT
    vc.category_id, v.model_name, v.brand,
    to_decimal_safe(v.daily_rate),
    to_bool_safe(v.is_automatic),
    to_int_safe(v.engine_power),
    to_int_safe(v.seat_count),
    v.fuel_type
FROM car_model_manual_validation v
JOIN car_category vc ON vc.category_name = v.category_name
WHERE v.validation_note = 'correct data'
ON CONFLICT (brand, model_name) DO NOTHING;

DELETE FROM car_model_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM car_model vm
              WHERE vm.brand = car_model_manual_validation.brand
                AND vm.model_name = car_model_manual_validation.model_name
                AND vm.daily_rate = to_decimal_safe(car_model_manual_validation.daily_rate)
                AND vm.is_automatic = to_bool_safe(car_model_manual_validation.is_automatic)
                AND vm.fuel_type = car_model_manual_validation.fuel_type);

UPDATE car_model_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';
 
UPDATE staff_manual_validation SET validation_note =
    CASE WHEN NOT (is_valid_text(id_document_number) AND length(trim(id_document_number)) > 6
                   AND is_valid_text(first_name) AND is_valid_text(last_name)
                   AND is_valid_text(role)
                   AND is_valid_text(branch_name)) THEN 'incomplete data'
         WHEN NOT EXISTS (SELECT 1 FROM branch b
                          WHERE b.branch_name = staff_manual_validation.branch_name) THEN 'no_fk(s)'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO staff (branch_id, id_document_number, first_name, last_name, role)
SELECT b.branch_id, v.id_document_number, v.first_name, v.last_name, v.role
FROM staff_manual_validation v
JOIN branch b ON b.branch_name = v.branch_name
WHERE v.validation_note = 'correct data'
ON CONFLICT (id_document_number) DO NOTHING;

DELETE FROM staff_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM staff s
              WHERE s.id_document_number = staff_manual_validation.id_document_number
                AND s.first_name = staff_manual_validation.first_name
                AND s.last_name = staff_manual_validation.last_name
                AND s.role = staff_manual_validation.role);

UPDATE staff_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';
 
UPDATE car_manual_validation SET validation_note =
    CASE WHEN NOT is_valid_text(license_plate)
              OR to_int_safe(year) IS NULL
              OR to_int_safe(year) NOT BETWEEN 2000 AND 2025
              OR to_int_safe(mileage) IS NULL
              OR NOT is_valid_text(status)
              OR status NOT IN ('available','rented','maintenance') THEN 'incomplete data'
         WHEN NOT EXISTS (SELECT 1 FROM car_model vm
                          WHERE vm.model_name = car_manual_validation.model_name
                            AND vm.brand = car_manual_validation.brand)
           OR NOT EXISTS (SELECT 1 FROM branch b
                          WHERE b.branch_name = car_manual_validation.branch_name)
           OR NOT EXISTS (SELECT 1 FROM insurance i
                          WHERE i.policy_number = car_manual_validation.policy_number) THEN 'no_fk(s)'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO car (model_id, branch_id, insurance_id, license_plate, color, year, mileage, status)
SELECT
    vm.model_id, b.branch_id, i.insurance_id,
    v.license_plate,
    CASE WHEN is_valid_text(v.color) THEN v.color ELSE NULL END,
    to_int_safe(v.year), to_int_safe(v.mileage), v.status
FROM car_manual_validation v
JOIN car_model vm ON vm.model_name = v.model_name AND vm.brand = v.brand
JOIN branch b ON b.branch_name = v.branch_name
JOIN insurance i ON i.policy_number = v.policy_number
WHERE v.validation_note = 'correct data'
ON CONFLICT (license_plate, branch_id, insurance_id, mileage) DO NOTHING;

DELETE FROM car_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM car c
              JOIN branch b ON b.branch_id = c.branch_id
              JOIN insurance i ON i.insurance_id = c.insurance_id
              WHERE c.license_plate = car_manual_validation.license_plate
                AND b.branch_name = car_manual_validation.branch_name
                AND i.policy_number = car_manual_validation.policy_number
                AND c.mileage = to_int_safe(car_manual_validation.mileage)
                AND c.status = car_manual_validation.status
                AND COALESCE(c.color,'') = COALESCE(car_manual_validation.color,''));

UPDATE car_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';
 
UPDATE rental_manual_validation SET validation_note =
    CASE WHEN to_date_safe(pickup_date) IS NULL
              OR to_date_safe(agreed_return_date) IS NULL
              OR NOT is_valid_text(status)
              OR status NOT IN ('active','completed','cancelled') THEN 'incomplete data'
         WHEN to_date_safe(agreed_return_date) <= to_date_safe(pickup_date) THEN 'incorrect data'
         WHEN to_date_safe(actual_return_date) IS NOT NULL
              AND to_date_safe(actual_return_date) < to_date_safe(pickup_date) THEN 'incorrect data'
         WHEN EXISTS (SELECT 1 FROM rental r
                      JOIN car c ON c.car_id = r.car_id
                      WHERE c.license_plate = rental_manual_validation.car_license_plate
                        AND r.pickup_date <= to_date_safe(rental_manual_validation.pickup_date)
                        AND (r.actual_return_date IS NULL
                             OR r.actual_return_date >= to_date_safe(rental_manual_validation.pickup_date))
                     ) THEN 'incorrect data'
         WHEN NOT EXISTS (SELECT 1 FROM driver_license d
                          JOIN customer cu ON cu.customer_id = d.customer_id
                          WHERE d.license_num = rental_manual_validation.customer_license_num)
           OR NOT EXISTS (SELECT 1 FROM car c
                          WHERE c.license_plate = rental_manual_validation.car_license_plate)
           OR NOT EXISTS (SELECT 1 FROM branch b
                          WHERE b.branch_name = rental_manual_validation.pickup_branch_name)
           OR NOT EXISTS (SELECT 1 FROM staff s
                          WHERE s.id_document_number = rental_manual_validation.staff_id_document_number) THEN 'no_fk(s)'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO rental (customer_id, car_id, pickup_branch_id, return_branch_id, staff_id, pickup_date, agreed_return_date, actual_return_date, status)
SELECT
    cu.customer_id, c.car_id, pb.branch_id, rb.branch_id, st.staff_id,
    to_date_safe(v.pickup_date), to_date_safe(v.agreed_return_date),
    to_date_safe(v.actual_return_date),
    v.status
FROM rental_manual_validation v
JOIN driver_license d ON d.license_num = v.customer_license_num
JOIN customer cu ON cu.customer_id = d.customer_id
JOIN car c ON c.license_plate = v.car_license_plate
JOIN branch pb ON pb.branch_name = v.pickup_branch_name
LEFT JOIN branch rb ON rb.branch_name = v.return_branch_name
JOIN staff st ON st.id_document_number = v.staff_id_document_number
WHERE v.validation_note = 'correct data'
ON CONFLICT (car_id, pickup_date) DO NOTHING;

DELETE FROM rental_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM rental r
              JOIN car c ON c.car_id = r.car_id
              WHERE c.license_plate = rental_manual_validation.car_license_plate
                AND r.pickup_date = to_date_safe(rental_manual_validation.pickup_date)
                AND r.agreed_return_date = to_date_safe(rental_manual_validation.agreed_return_date)
                AND r.status = rental_manual_validation.status
                AND r.actual_return_date IS NOT DISTINCT FROM to_date_safe(rental_manual_validation.actual_return_date));

UPDATE rental_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';
 
UPDATE payment_manual_validation SET validation_note =
    CASE WHEN NOT is_valid_decimal(amount)
              OR to_timestamp_safe(payment_timestamp) IS NULL
              OR NOT is_valid_text(payment_method)
              OR NOT is_valid_text(payment_reason)
              OR to_date_safe(pickup_date) IS NULL
              OR (payment_method <> 'Cash' AND NOT is_valid_int(transaction_id)) THEN 'incomplete data'
         WHEN to_timestamp_safe(payment_timestamp)::DATE < to_date_safe(pickup_date) THEN 'incorrect data'
         WHEN NOT EXISTS (SELECT 1 FROM rental r
                          JOIN car c ON c.car_id = r.car_id
                          WHERE c.license_plate = payment_manual_validation.car_license_plate
                            AND r.pickup_date = to_date_safe(payment_manual_validation.pickup_date)) THEN 'no_fk(s)'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO payment (rental_id, amount, payment_date, payment_method, payment_reason, transaction_id)
SELECT
    r.rental_id,
    to_decimal_safe(v.amount),
    to_timestamp_safe(v.payment_timestamp),
    v.payment_method, v.payment_reason,
    CASE WHEN v.payment_method = 'Cash' THEN NULL ELSE to_int_safe(v.transaction_id) END
FROM payment_manual_validation v
JOIN car c ON c.license_plate = v.car_license_plate
JOIN rental r ON r.car_id = c.car_id AND r.pickup_date = to_date_safe(v.pickup_date)
WHERE v.validation_note = 'correct data'
ON CONFLICT (rental_id, payment_date) DO NOTHING;

DELETE FROM payment_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM payment p
              JOIN rental r ON r.rental_id = p.rental_id
              JOIN car c ON c.car_id = r.car_id
              WHERE c.license_plate = payment_manual_validation.car_license_plate
                AND r.pickup_date = to_date_safe(payment_manual_validation.pickup_date)
                AND p.payment_date = to_timestamp_safe(payment_manual_validation.payment_timestamp)
                AND p.amount = to_decimal_safe(payment_manual_validation.amount)
                AND p.payment_method = payment_manual_validation.payment_method
                AND p.payment_reason = payment_manual_validation.payment_reason);

UPDATE payment_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';
 
UPDATE damage_report_manual_validation SET validation_note =
    CASE WHEN NOT is_valid_text(description)
              OR NOT is_valid_text(paid_by)
              OR paid_by NOT IN ('customer','company','insurance')
              OR to_timestamp_safe(report_timestamp) IS NULL
              OR to_date_safe(pickup_date) IS NULL THEN 'incomplete data'
         WHEN to_timestamp_safe(report_timestamp)::DATE < to_date_safe(pickup_date) THEN 'incorrect data'
         WHEN NOT EXISTS (SELECT 1 FROM rental r
                          JOIN car c ON c.car_id = r.car_id
                          WHERE c.license_plate = damage_report_manual_validation.car_license_plate
                            AND r.pickup_date = to_date_safe(damage_report_manual_validation.pickup_date))
           OR NOT EXISTS (SELECT 1 FROM staff s
                          WHERE s.id_document_number = damage_report_manual_validation.staff_id_document_number) THEN 'no_fk(s)'
         ELSE 'correct data' END
WHERE validation_note = 'new';
 
INSERT INTO damage_report (rental_id, staff_id, description, repair_cost, paid_by, report_date)
SELECT
    r.rental_id, st.staff_id,
    v.description,
    to_decimal_safe(v.repair_cost),
    v.paid_by,
    to_timestamp_safe(v.report_timestamp)::DATE
FROM damage_report_manual_validation v
JOIN car c ON c.license_plate = v.car_license_plate
JOIN rental r ON r.car_id = c.car_id AND r.pickup_date = to_date_safe(v.pickup_date)
JOIN staff st ON st.id_document_number = v.staff_id_document_number
WHERE v.validation_note = 'correct data'
ON CONFLICT (rental_id) DO NOTHING;

DELETE FROM damage_report_manual_validation
WHERE validation_note = 'correct data'
  AND EXISTS (SELECT 1 FROM damage_report dr
              JOIN rental r ON r.rental_id = dr.rental_id
              JOIN car c ON c.car_id = r.car_id
              WHERE c.license_plate = damage_report_manual_validation.car_license_plate
                AND r.pickup_date = to_date_safe(damage_report_manual_validation.pickup_date)
                AND dr.report_date = to_timestamp_safe(damage_report_manual_validation.report_timestamp)::DATE
                AND dr.description = damage_report_manual_validation.description
                AND dr.paid_by = damage_report_manual_validation.paid_by
                AND dr.repair_cost IS NOT DISTINCT FROM to_decimal_safe(damage_report_manual_validation.repair_cost));

UPDATE damage_report_manual_validation SET validation_note = 'key_duplicate'
WHERE validation_note = 'correct data';

TRUNCATE tmp_locations, tmp_people, tmp_car, tmp_rentals, tmp_financials;







