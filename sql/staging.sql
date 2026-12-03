/*

Setup

*/

CREATE OR REPLACE VIEW staging.housing AS
SELECT
	region_id,
	size_rank,
	region_name,
	region_type,
	state_name,
	DATE_TRUNC('month', date)::DATE AS date,
	home_value
FROM raw.housing;


CREATE OR REPLACE VIEW staging.rent AS
SELECT
	region_id,
	size_rank,
	region_name,
	region_type,
	state_name,
	DATE_TRUNC('month', date)::DATE AS date,
	rent_value
FROM raw.rent;


CREATE OR REPLACE VIEW staging.rates AS
SELECT
	DATE_TRUNC('month', observation_date)::DATE AS date,
	ROUND(AVG(mortgage_rate), 4) AS avg_mortgage_rate
FROM raw.rates
GROUP BY month;