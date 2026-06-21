-- 1. Monthly rental volume and revenue with avg rental days
SELECT d.calendar_month,
       COUNT(*) AS rentals,
       SUM(fr.total_cost) AS revenue,
       ROUND(AVG(fr.rental_days), 1) AS avg_rental_days
FROM fact_rental fr
JOIN dim_date d ON d.full_date = fr.pickup_date
GROUP BY d.calendar_month
ORDER BY d.calendar_month

-- 2. Revenue by car category with avg per rent
SELECT cc.category_name,
       COUNT(*) AS rentals,
       SUM(fr.total_cost) AS revenue,
       ROUND(AVG(fr.total_cost), 2) AS avg_revenue_per_rental
FROM fact_rental fr
JOIN dim_car dc ON dc.car_id = fr.car_id
JOIN dim_car_model cm ON cm.model_id = dc.model_id
JOIN dim_car_category cc ON cc.category_id = cm.category_id
GROUP BY cc.category_name
ORDER BY revenue DESC;

-- 3. Branch performance: rentals, revenue, repair cost, moeny saved by insurance
SELECT b.branch_name,
       COUNT(fr.rental_id) AS rentals,
       SUM(fr.total_cost) AS rental_revenue,
       COUNT(dmg.rental_id) AS damage_reports,
       COALESCE(SUM(dmg.repair_cost) FILTER (WHERE dmg.paid_by = 'company'), 0) AS repair_cost_to_company,
	   COALESCE(SUM(dmg.repair_cost), 0) AS total_repair_cost,
	   COALESCE(SUM(dmg.repair_cost), 0) - COALESCE(SUM(dmg.repair_cost) FILTER (WHERE dmg.paid_by = 'company'), 0) AS money_saved
FROM fact_rental fr
JOIN dim_branch b ON b.branch_id = fr.pickup_branch_id
LEFT JOIN fact_damage_report dmg ON dmg.rental_id = fr.rental_id
GROUP BY b.branch_name
ORDER BY rental_revenue DESC;