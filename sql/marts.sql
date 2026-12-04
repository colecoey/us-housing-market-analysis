/*

Setup

*/

-- Combine relavent data
CREATE OR REPLACE VIEW marts.housing_market AS
SELECT 
	h.region_id,
	h.size_rank,
	h.region_name,
	h.region_type,
	h.state_name,
	h.date,
	h.home_value,
	r.rent_value,
	rs.avg_mortgage_rate
FROM staging.housing AS h
LEFT JOIN staging.rent AS r
	ON h.region_id = r.region_id AND h.date = r.date
JOIN staging.rates AS rs
	ON h.date = rs.date;





/*

Modeling

*/

-- Region dimension
CREATE OR REPLACE VIEW marts.dim_region AS
SELECT DISTINCT
	region_id,
	region_name,
	region_type,
	state_name,
	size_rank
FROM staging.housing;


-- Date dimension
CREATE OR REPLACE VIEW marts.dim_date AS
WITH days AS (
SELECT generate_series(
	'2000-01-01'::DATE,
	'2026-12-31'::DATE,
	INTERVAL '1 day'
):: DATE as date
)

SELECT
	TO_CHAR(date, 'YYYYMMDD')::INT AS date_id,
	date,
	EXTRACT(YEAR FROM date)::INT AS year,
	EXTRACT(QUARTER FROM date)::INT AS quarter,
	EXTRACT(MONTH FROM date)::INT AS month,
	TO_CHAR(date, 'FMMonth') AS month_name,
	TO_CHAR(date, 'YYYY-MM') AS year_month
FROM days;


/*

Analysis

*/


CREATE OR REPLACE VIEW marts.fact_housing_metrics AS

-- mortgage inputs for monthly payment
WITH mortgage AS (
	SELECT
		*,
		home_value * 0.80 AS principal,
		avg_mortgage_rate / 100.0 / 12.0 AS monthly_rate,
		360 AS num_payments
	FROM marts.housing_market
),
-- calculate monthly payment (based on 20% down 30 year fixed)
monthly AS (
SELECT
	*,
	ROUND(
		principal * monthly_rate *
		POWER(1 + monthly_rate, num_payments)
		/
		(POWER(1 + monthly_rate, num_payments) - 1),
		2
	)AS monthly_payment
FROM mortgage
),
payment_comparison AS (
SELECT
	*,
	LAG(home_value, 12) OVER (
		PARTITION BY region_id
		ORDER BY date
	) AS previous_year_value,
	LAG(monthly_payment, 12) OVER (
		PARTITION BY region_id
		ORDER BY date
	) AS previous_year_payment,
	LEAD(monthly_payment, 3) OVER (
		PARTITION BY region_id
		ORDER BY date
	) AS wait_3_months,
	LEAD(monthly_payment, 6) OVER (
		PARTITION BY region_id
		ORDER BY date
	) AS wait_6_months,
	LEAD(monthly_payment, 12) OVER (
		PARTITION BY region_id
		ORDER BY date
	) AS wait_a_year
FROM monthly
)

SELECT
	region_id,
	TO_CHAR(date, 'YYYYMMDD')::INT AS date_id,
	home_value,
	avg_mortgage_rate,
	rent_value,
	previous_year_value,	
	previous_year_payment,
	monthly_payment,
	wait_3_months,
	wait_6_months,
	wait_a_year,
	wait_3_months - monthly_payment AS wait_3_months_diff,
	wait_6_months - monthly_payment AS wait_6_months_diff,
	wait_a_year - monthly_payment AS wait_a_year_diff,
	ROUND(
	((monthly_payment - previous_year_payment) / 
	NULLIF(previous_year_payment, 0)) * 100.0
	, 2) AS pct_yoy_payment_growth,
	ROUND(
	((home_value - previous_year_value) / 
	NULLIF(previous_year_value, 0)) * 100.0
	, 2) AS pct_yoy_value_growth,
	ROUND(
	monthly_payment - rent_value
	, 2) AS buy_vs_rent_diff,
	ROUND(
	home_value / NULLIF(rent_value * 12, 0)
	, 2) AS price_to_rent_ratio
FROM payment_comparison;

