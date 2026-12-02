-- Inspect data
SELECT * 
FROM raw.housing
LIMIT 5;

-- Amount of data and regions
SELECT
	COUNT(*) AS total_rows,
	COUNT(DISTINCT region_id) AS unique_regions
FROM raw.housing;

-- Rows per region
SELECT 
	region_id,
	COUNT(*) AS total_rows
FROM raw.housing
GROUP BY region_id;

-- Latest and earliest dates
SELECT
	MAX(date) AS latest,
	MIN(date) AS earliest
FROM raw.housing;

-- Descriptive data on latest housing values
WITH latest_housing_values AS (
SELECT
	ROUND(MIN(home_value), 2) AS min_house_value,
	ROUND(MAX(home_value), 2) AS max_house_value,
	ROUND(AVG(home_value), 2) AS avg_house_value,
	ROUND(STDDEV(home_value), 2) AS standard_deviation
FROM raw.housing
WHERE date = (SELECT MAX(date) FROM raw.housing) AND region_type = 'msa'
)

SELECT * FROM latest_housing_values

-- Total rows by region type
SELECT
	region_type,
	COUNT(*) AS total
FROM raw.housing
GROUP BY region_type
ORDER BY total DESC;

-- Missing house value count and pct by year 
SELECT
	EXTRACT(YEAR FROM date) AS year,
	COUNT(*) - COUNT(home_value) AS missing_per_year,
	COUNT(*) AS total,
	ROUND(
		100.0 * (COUNT(*) - COUNT(home_value)) / COUNT(*) 
		, 2) AS missing_pct
FROM raw.housing
GROUP BY year
ORDER BY missing_pct DESC;

-- Missing house value vs total
SELECT
	COUNT(*) - COUNT(home_value) AS missing_values,
	COUNT(*) AS total
FROM raw.housing;

-- Missing house value pct by region
SELECT
	region_name,
	ROUND(
	100.0 * (COUNT(*) - COUNT(home_value)) / COUNT(*) 
	, 2) AS missing_pct
FROM raw.housing
GROUP BY region_name
ORDER BY 2 DESC;


-- Missing house value pct by state
SELECT
	state_name,
	ROUND(
	100.0 * (COUNT(*) - COUNT(home_value)) / COUNT(*) 
	, 2) AS missing_pct
FROM raw.housing
WHERE state_name IS NOT NULL
GROUP BY state_name
ORDER BY 2 DESC;


-- Earliest date by region
SELECT
	region_id,
	MIN(date)
FROM raw.housing
WHERE home_value IS NOT NULL
GROUP BY region_id;


SELECT
	COUNT(DISTINCT h.region_id) AS unique_housing_regions,
	COUNT(DISTINCT r.region_id) AS unique_rent_regions
FROM raw.housing AS h
JOIN raw.rent AS r
	ON h.region_id = r.region_id AND h.date = r.date


-- Regions in housing that are not in rent table
SELECT
	region_id,
	region_name
FROM raw.housing
WHERE region_id NOT IN (SELECT region_id FROM raw.rent)
GROUP BY region_id, region_name;
	