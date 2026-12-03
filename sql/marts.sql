/*

Setup

*/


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