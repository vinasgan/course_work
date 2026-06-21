-- Connection to oltp

CREATE EXTENSION IF NOT EXISTS postgres_fdw;

CREATE SERVER IF NOT EXISTS oltp_server
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'localhost', port '5432', dbname 'course_work_oltp');

CREATE USER MAPPING IF NOT EXISTS FOR CURRENT_USER
    SERVER oltp_server
    OPTIONS (user 'postgres', password 'password');

DROP SCHEMA IF EXISTS oltp CASCADE;
CREATE SCHEMA oltp;

IMPORT FOREIGN SCHEMA public
    LIMIT TO (address, customer, driver_license, car_category, car_model,
              insurance, branch, staff, car, rental, payment, damage_report)
    FROM SERVER oltp_server
    INTO oltp;

CREATE OR REPLACE FUNCTION get_date(d DATE) RETURNS DATE AS $$
BEGIN
    IF d IS NULL THEN RETURN NULL; END IF;
    INSERT INTO dim_date (full_date, year, quarter, month, month_name, day, calendar_month)
    VALUES (d, EXTRACT(YEAR FROM d)::INT, EXTRACT(QUARTER FROM d)::INT,
            EXTRACT(MONTH FROM d)::INT, trim(to_char(d, 'Month')),
            EXTRACT(DAY FROM d)::INT, to_char(d, 'YYYY/FMMM'))
    ON CONFLICT (full_date) DO NOTHING;
    RETURN d;
END $$ LANGUAGE plpgsql;

-- Data insertion

INSERT INTO dim_branch (street, city_name, country_name, branch_name, phone)
SELECT a.street, a.city_name, a.country_name, b.branch_name, b.phone
FROM oltp.branch b
JOIN oltp.address a ON a.address_id = b.address_id
WHERE NOT EXISTS (SELECT 1 FROM dim_branch d WHERE d.phone = b.phone)
ON CONFLICT (phone) DO NOTHING;

INSERT INTO dim_car_category (category_name, description)
SELECT cc.category_name, cc.description
FROM oltp.car_category cc
WHERE NOT EXISTS (SELECT 1 FROM dim_car_category d WHERE d.category_name = cc.category_name)
ON CONFLICT (category_name) DO NOTHING;

INSERT INTO dim_car_model (category_id, model_name, daily_rate, is_automatic, engine_power, seat_count, fuel_type)
SELECT dcc.category_id,
       cm.brand || ' ' || cm.model_name,
       cm.daily_rate, cm.is_automatic, cm.engine_power, cm.seat_count, cm.fuel_type
FROM oltp.car_model cm
JOIN oltp.car_category occ ON occ.category_id = cm.category_id
JOIN dim_car_category dcc ON dcc.category_name = occ.category_name
WHERE NOT EXISTS (
    SELECT 1 FROM dim_car_model d
    WHERE d.model_name = cm.brand || ' ' || cm.model_name)
ON CONFLICT (model_name) DO NOTHING;

INSERT INTO dim_staff (branch_id, id_document_number, full_name, role)
SELECT db.branch_id, s.id_document_number, s.first_name || ' ' || s.last_name, s.role
FROM oltp.staff s
JOIN oltp.branch ob ON ob.branch_id = s.branch_id
JOIN dim_branch db ON db.phone = ob.phone
WHERE NOT EXISTS (SELECT 1 FROM dim_staff d WHERE d.id_document_number = s.id_document_number)
ON CONFLICT (id_document_number) DO NOTHING;

INSERT INTO dim_customer (full_name, email, phone, issuing_country,
                          license_expiration_date, license_class, is_valid)
SELECT c.first_name || ' ' || c.last_name, c.email, c.phone,
       dl.issuing_country, dl.expiration_date, dl.license_class,
       (dl.expiration_date > CURRENT_DATE)
FROM oltp.customer c
JOIN oltp.driver_license dl ON dl.customer_id = c.customer_id
WHERE NOT EXISTS (
    SELECT 1 FROM dim_customer d
    WHERE d.phone = c.phone
      AND d.full_name = c.first_name || ' ' || c.last_name
      AND COALESCE(d.email,'') = COALESCE(c.email,'')
      AND d.issuing_country = dl.issuing_country
      AND d.license_expiration_date = dl.expiration_date
      AND d.license_class = dl.license_class);

UPDATE dim_customer SET is_valid = (license_expiration_date > CURRENT_DATE);

INSERT INTO dim_car (license_plate, model_id, branch_id, insurance_provider,
                     insurance_expiry_date, coverage_type, insurance_price,
                     color, year, mileage, status, is_valid)
SELECT car.license_plate, dcm.model_id, db.branch_id, ins.provider,
       ins.expiry_date, ins.coverage_type, ins.price,
       car.color, car.year, car.mileage, car.status,
       (ins.expiry_date > CURRENT_DATE)
FROM oltp.car car
JOIN oltp.car_model ocm ON ocm.model_id = car.model_id
JOIN dim_car_model dcm ON dcm.model_name = ocm.brand || ' ' || ocm.model_name
JOIN oltp.branch ob ON ob.branch_id = car.branch_id
JOIN dim_branch db ON db.phone = ob.phone
JOIN oltp.insurance ins ON ins.insurance_id = car.insurance_id
WHERE NOT EXISTS (
    SELECT 1 FROM dim_car d
    WHERE d.license_plate = car.license_plate
      AND d.mileage = car.mileage
      AND d.branch_id = db.branch_id
      AND d.insurance_expiry_date = ins.expiry_date
      AND d.insurance_price = ins.price
      AND d.insurance_provider = ins.provider
      AND d.coverage_type = ins.coverage_type
      AND d.year = car.year
      AND d.status = car.status
      AND COALESCE(d.color,'') = COALESCE(car.color,''));

UPDATE dim_car SET is_valid = (insurance_expiry_date > CURRENT_DATE);

INSERT INTO fact_rental (oltp_rental_id, customer_id, car_id, pickup_branch_id, return_branch_id, staff_id,
                         pickup_date, return_date, rental_days, total_cost)
SELECT r.rental_id, dcust.customer_id, dcar.car_id, dpb.branch_id, drb.branch_id, dst.staff_id,
       get_date(r.pickup_date), get_date(r.actual_return_date),
       (r.actual_return_date - r.pickup_date),
       (r.actual_return_date - r.pickup_date) * dcm.daily_rate
FROM oltp.rental r
JOIN oltp.customer oc ON oc.customer_id = r.customer_id
JOIN (SELECT DISTINCT ON (phone) customer_id, phone
      FROM dim_customer
      ORDER BY phone, license_expiration_date DESC, customer_id DESC) dcust
  ON dcust.phone = oc.phone
JOIN oltp.car ocar ON ocar.car_id = r.car_id
JOIN oltp.insurance oins ON oins.insurance_id = ocar.insurance_id
JOIN oltp.branch ocb ON ocb.branch_id = ocar.branch_id
JOIN dim_branch dcb ON dcb.phone = ocb.phone
JOIN dim_car dcar ON dcar.license_plate = ocar.license_plate
                 AND dcar.mileage = ocar.mileage
                 AND dcar.branch_id = dcb.branch_id
                 AND dcar.insurance_expiry_date = oins.expiry_date
                 AND dcar.insurance_price = oins.price
                 AND dcar.insurance_provider = oins.provider
                 AND dcar.coverage_type = oins.coverage_type
                 AND dcar.year = ocar.year
                 AND dcar.status = ocar.status
                 AND COALESCE(dcar.color,'') = COALESCE(ocar.color,'')
JOIN dim_car_model dcm ON dcm.model_id = dcar.model_id
JOIN oltp.branch opb ON opb.branch_id = r.pickup_branch_id
JOIN dim_branch dpb ON dpb.phone = opb.phone
LEFT JOIN oltp.branch orb ON orb.branch_id = r.return_branch_id
LEFT JOIN dim_branch drb ON drb.phone = orb.phone
JOIN oltp.staff ost ON ost.staff_id = r.staff_id
JOIN dim_staff dst ON dst.id_document_number = ost.id_document_number
WHERE r.actual_return_date IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM fact_rental fr WHERE fr.oltp_rental_id = r.rental_id);

INSERT INTO fact_payment (rental_id, payment_date, amount, payment_method, payment_reason, transaction_id)
SELECT fr.rental_id, get_date(p.payment_date::DATE),
       p.amount, p.payment_method, p.payment_reason, p.transaction_id
FROM oltp.payment p
JOIN fact_rental fr ON fr.oltp_rental_id = p.rental_id
WHERE NOT EXISTS (
    SELECT 1 FROM fact_payment fp
    WHERE fp.rental_id = fr.rental_id
      AND fp.payment_date = p.payment_date::DATE
      AND fp.amount = p.amount
      AND fp.payment_reason = p.payment_reason);

INSERT INTO fact_damage_report (rental_id, staff_id, report_date, description, repair_cost, paid_by)
SELECT fr.rental_id, dst.staff_id, get_date(dr.report_date),
       dr.description, dr.repair_cost, dr.paid_by
FROM oltp.damage_report dr
JOIN fact_rental fr ON fr.oltp_rental_id = dr.rental_id
JOIN oltp.staff ost ON ost.staff_id = dr.staff_id
JOIN dim_staff dst ON dst.id_document_number = ost.id_document_number
WHERE dr.repair_cost IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM fact_damage_report fd WHERE fd.rental_id = fr.rental_id);


