CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS marts;



CREATE TABLE IF NOT EXISTS raw.housing (
	region_id INTEGER,
	size_rank INTEGER NOT NULL,
	region_name TEXT NOT NULL,
	region_type TEXT NOT NULL,
	state_name TEXT,
	date DATE,
	home_value NUMERIC,
	PRIMARY KEY(region_id, date)
);


CREATE TABLE IF NOT EXISTS raw.rent (
	region_id INTEGER,
	size_rank INTEGER NOT NULL,
	region_name TEXT NOT NULL,
	region_type TEXT NOT NULL,
	state_name TEXT,
	date DATE,
	rent_value NUMERIC,
	PRIMARY KEY(region_id, date)
);

CREATE TABLE IF NOT EXISTS raw.rates (
	observation_date DATE PRIMARY KEY,
	mortgage_rate NUMERIC NOT NULL CHECK (mortgage_rate > 0)
);

