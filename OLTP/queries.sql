-- 1. Late cars (agreed date < current date) with info (how ago rented, late)  
SELECT c.first_name || ' ' || c.last_name AS customer,
       cm.brand || ' ' || cm.model_name AS car,
       car.license_plate,
       b.branch_name AS pickup_branch,
       r.pickup_date,
       (CURRENT_DATE - r.pickup_date) AS days_out,
       r.agreed_return_date,
	   CURRENT_DATE - r.agreed_return_date AS late_days                    
FROM rental r
JOIN customer c ON c.customer_id = r.customer_id
JOIN car ON car.car_id = r.car_id
JOIN car_model cm ON cm.model_id = car.model_id
JOIN branch b  ON b.branch_id = r.pickup_branch_id
WHERE r.actual_return_date IS NULL AND agreed_return_date < CURRENT_DATE;

-- 2. Driver license already expired or expiring within the next 30 days,
SELECT c.first_name || ' ' || c.last_name AS customer,
       c.phone,
       dl.expiration_date,
       CASE WHEN dl.expiration_date < CURRENT_DATE THEN 'expired'
            ELSE 'expiring soon' END AS license_status
FROM customer c
JOIN driver_license dl ON dl.customer_id = c.customer_id
WHERE dl.expiration_date <= CURRENT_DATE + 30
ORDER BY dl.expiration_date;

-- 3. Total cars, available, rented by branches
SELECT b.branch_name,
       COUNT(DISTINCT car.car_id) AS total_cars,
       COUNT(DISTINCT active.car_id) AS cars_on_rent,
       COUNT(DISTINCT car.car_id) - COUNT(DISTINCT active.car_id) AS cars_available
FROM branch b
JOIN car ON car.branch_id = b.branch_id
LEFT JOIN rental active ON active.car_id = car.car_id
                       AND active.actual_return_date IS NULL
GROUP BY b.branch_name
ORDER BY cars_on_rent DESC;