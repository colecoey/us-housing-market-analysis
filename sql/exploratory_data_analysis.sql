/*
	Housing data exploratory analysis
*/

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

SELECT * FROM latest_housing_values;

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
	region_id,
	region_name,
	ROUND(
	100.0 * (COUNT(*) - COUNT(home_value)) / COUNT(*) 
	, 2) AS missing_pct
FROM raw.housing
GROUP BY 1,2
ORDER BY 3 DESC;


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


-- Earliest ava housing value by region
SELECT 
	region_id,
	MIN(date) AS earliest_date
FROM raw.housing
WHERE home_value IS NOT NULL
GROUP BY region_id
ORDER BY 2;


-- regions in housing and rent
SELECT
    COUNT(DISTINCT h.region_id) AS shared_regions
FROM raw.housing AS h
JOIN raw.rent AS r
    ON h.region_id = r.region_id AND h.date = r.date;


-- Regions in housing that are not in rent table
SELECT DISTINCT
	region_id,
	region_name
FROM raw.housing
WHERE region_id NOT IN (SELECT region_id FROM raw.rent);


-- Earliest date with housing and rent values
SELECT 
	MIN(h.date) AS earliest_date
FROM raw.housing AS h
JOIN raw.rent AS r
	ON h.region_id = r.region_id AND h.date = r.date
WHERE home_value IS NOT NULL AND rent_value IS NOT NULL;


-- see if any region names are inconsistent
SELECT DISTINCT
	h.region_id,
	h.region_name,
	r.region_name
FROM raw.housing AS h
JOIN raw.rent AS r
	ON h.region_id = r.region_id AND h.date = r.date
WHERE h.region_name != r.region_name
ORDER BY 1;



/*
	Rent data exploratory analysis
*/

-- Inspect data
SELECT *
FROM raw.rent
LIMIT 5;


-- Amount of data and regions
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT region_id) AS unique_regions
FROM raw.rent;


-- Latest and earliest dates
SELECT
    MAX(date) AS latest,
    MIN(date) AS earliest
FROM raw.rent;


-- Descriptive data on latest rental values
SELECT
    ROUND(MIN(rent_value), 2) AS min_rent_value,
    ROUND(MAX(rent_value), 2) AS max_rent_value,
    ROUND(AVG(rent_value), 2) AS avg_rent_value,
    ROUND(STDDEV(rent_value), 2) AS standard_deviation
FROM raw.rent
WHERE date = (SELECT MAX(date) FROM raw.rent)
    AND region_type = 'msa';


-- Missing rental values vs total
SELECT
    COUNT(*) - COUNT(rent_value) AS missing_values,
    COUNT(*) AS total
FROM raw.rent;


-- Missing rental value count and pct by year
SELECT
    EXTRACT(YEAR FROM date) AS year,
    COUNT(*) - COUNT(rent_value) AS missing_per_year,
    COUNT(*) AS total,
    ROUND(
        100.0 * (COUNT(*) - COUNT(rent_value)) / COUNT(*),
        2
    ) AS missing_pct
FROM raw.rent
GROUP BY year
ORDER BY missing_pct DESC;


-- Missing rental value pct by region
SELECT
    region_id,
    region_name,
    ROUND(
        100.0 * (COUNT(*) - COUNT(rent_value)) / COUNT(*),
        2
    ) AS missing_pct
FROM raw.rent
GROUP BY region_id, region_name
ORDER BY missing_pct DESC;

-- Rental data completeness by region in 2025
SELECT
    region_id,
    region_name,
    COUNT(*) AS total_observations,
    COUNT(rent_value) AS available_observations,
    ROUND(
        100.0 * (COUNT(*) - COUNT(rent_value)) / COUNT(*),
        2
    ) AS missing_pct
FROM raw.rent
WHERE EXTRACT(YEAR FROM date) = 2025
GROUP BY region_id, region_name
ORDER BY missing_pct DESC;

-- Earliest available rental value by region
SELECT
    region_id,
    MIN(date) AS earliest_date
FROM raw.rent
WHERE rent_value IS NOT NULL
GROUP BY region_id
ORDER BY earliest_date;



/*
	Rate data exploratory analysis
	
*/



-- Inspect data
SELECT *
FROM raw.rates
LIMIT 10;

-- Check for duplicate rates
SELECT DISTINCT observation_date
FROM raw.rates
GROUP BY observation_date
HAVING COUNT(*) > 1;

-- Inspect date coverage
SELECT
	MAX(observation_date) AS latest,
	MIN(observation_date) AS earliest
FROM raw.rates;


-- Group weekly rates to match granularity of other data
SELECT
	ROUND(AVG(mortgage_rate), 4),
	DATE_TRUNC('month', observation_date)::DATE AS months
FROM raw.rates
GROUP BY months
ORDER BY 2;

-- Inspect rates for current year
SELECT
	MAX(mortgage_rate) AS highest_rate,
	MIN(mortgage_rate) AS lowest_rate,
	AVG(mortgage_rate) AS average_rate
FROM raw.rates
WHERE EXTRACT(YEAR FROM observation_date) = 2026;