CREATE SCHEMA stg;
GO
CREATE SCHEMA dim;
GO
CREATE SCHEMA fact;
GO

--Load all files
CREATE TABLE stg.vahan_maker (
 id INT,
 [date] DATE,
 state_name NVARCHAR(100),
 state_code INT,
 rto NVARCHAR(200),
 rto_code NVARCHAR(20),
 registration_type NVARCHAR(200),
 registrations INT
);

BULK INSERT stg.vahan_maker
FROM "D:\Documents\Data Analysis Projects\VIO and Aftermarket Sales\VAHAN\registrations-by-maker.csv"
WITH (
 FORMAT = 'CSV',
 FIELDQUOTE = '"',
 FIRSTROW = 2,
 CODEPAGE = '65001',
 TABLOCK
);

CREATE TABLE stg.vahan_fuel(
 id INT,
 [date] DATE,
 state_name NVARCHAR(100),
 state_code INT,
 rto NVARCHAR(200),
 rto_code NVARCHAR(20),
 registration_type NVARCHAR(200),
 registrations INT
);

BULK INSERT stg.vahan_fuel
FROM "D:\Documents\Data Analysis Projects\VIO and Aftermarket Sales\VAHAN\vehicle-registrations-by-fuel-type.csv"
WITH (
 FORMAT = 'CSV',
 FIELDQUOTE = '"',
 FIRSTROW = 2,
 CODEPAGE = '65001',
 TABLOCK
);

CREATE TABLE stg.model_sales (
 fy NVARCHAR(20),
 proxy_vehicle NVARCHAR(100),
 maker_group NVARCHAR(100),
 units_all_fuels INT,
 maker_total_sales INT,
 [status] NVARCHAR(20),
 [source] NVARCHAR(20),
 source_url NVARCHAR(200),
 needs_review INT,
);

BULK INSERT stg.model_sales
FROM "D:\Documents\Data Analysis Projects\VIO and Aftermarket Sales\Final Data\model_sales_fy2023_fy2026_clean.csv"
WITH (
 FORMAT = 'CSV',
 FIELDQUOTE = '"',
 FIRSTROW = 2,
 CODEPAGE = '65001',
 TABLOCK
);

--SELECT*
--FROM stg.model_sales

CREATE TABLE dim.maker_map (
 vahan_name NVARCHAR(50),
 maker_group NVARCHAR(20),
 ev_only_maker INT,
 include_flag INT
);

BULK INSERT dim.maker_map
FROM "D:\Documents\Data Analysis Projects\VIO and Aftermarket Sales\Final Data\dim_maker_map.csv"
WITH (
 FORMAT = 'CSV',
 FIELDQUOTE = '"',
 FIRSTROW = 2,
 CODEPAGE = '65001',
 TABLOCK
);

--SELECT*
--FROM dim.maker_map

CREATE TABLE dim.fuel_map (
 vahan_fuel NVARCHAR(50),
 fuel_group NVARCHAR(100)
);

BULK INSERT dim.fuel_map
FROM "D:\Documents\Data Analysis Projects\VIO and Aftermarket Sales\Final Data\dim_fuel_map.csv"
WITH (
 FORMAT = 'CSV',
 FIELDQUOTE = '"',
 FIRSTROW = 2,
 CODEPAGE = '65001',
 TABLOCK
);

--SELECT*
--FROM dim.fuel_map

CREATE TABLE dim.vehicle (
 schedule_vehicle NVARCHAR(100),
 powertrain NVARCHAR(100),
 segment_bucket NVARCHAR(100),
 sales_model NVARCHAR(100),
 maker_group NVARCHAR(100)
);

BULK INSERT dim.vehicle
FROM "D:\Documents\Data Analysis Projects\VIO and Aftermarket Sales\Final Data\dim_vehicle.csv"
WITH (
 FORMAT = 'CSV',
 FIELDQUOTE = '"',
 FIRSTROW = 2,
 CODEPAGE = '65001',
 TABLOCK,
 ROWTERMINATOR = '0x0a'
);

--SELECT*
--FROM dim.vehicle

CREATE TABLE dim.assumption (
 assumption_type NVARCHAR(100),
 sales_model_or_vehicle NVARCHAR(100),
 powertrain NVARCHAR(100),
 [key] NVARCHAR(100),
 [value] float,
 unit NVARCHAR(100),
 basis NVARCHAR(100),
);

BULK INSERT dim.assumption
FROM "D:\Documents\Data Analysis Projects\VIO and Aftermarket Sales\Final Data\dim_assumptions_merged_clean.csv"
WITH (
 FORMAT = 'CSV',
 FIELDQUOTE = '"',
 FIRSTROW = 2,
 CODEPAGE = '65001',
 TABLOCK
);

--SELECT*
--FROM dim.assumption

CREATE TABLE dim.acma_aftermarket (
 fy NVARCHAR (20),
 acma_aftermarket_inr_cr INT
);

BULK INSERT dim.acma_aftermarket
FROM "D:\Documents\Data Analysis Projects\VIO and Aftermarket Sales\Final Data\dim_acma_aftermarket.csv"
WITH (
 FORMAT = 'CSV',
 FIELDQUOTE = '"',
 FIRSTROW = 2,
 CODEPAGE = '65001',
 TABLOCK
);

--SELECT*
--FROM dim.acma_aftermarket

CREATE TABLE dim.service_schedule (
 schedule_id NVARCHAR(50),
 proxy_vehicle NVARCHAR(100),
 segment_bucket NVARCHAR(100),
 powertrain NVARCHAR(20),
 component_key NVARCHAR(100),
 action_type NVARCHAR(50),
 interval_km INT,	
 interval_months INT,
 severity_factor INT,
 source_note NVARCHAR(200),
 verification_status NVARCHAR(50)
);

BULK INSERT dim.service_schedule
FROM "D:\Documents\Data Analysis Projects\VIO and Aftermarket Sales\Final Data\dim_service_schedule.csv"
WITH (
 FORMAT = 'CSV',
 FIELDQUOTE = '"',
 FIRSTROW = 2,
 CODEPAGE = '65001',
 TABLOCK
);

--SELECT*
--FROM dim.service_schedule

CREATE TABLE dim.part_prices (
 price_id NVARCHAR(20),
 proxy_vehicle NVARCHAR(100),
 component_key NVARCHAR(100),
 part_tier NVARCHAR(100),
 manufacturer_or_supplier NVARCHAR(50),
 unit_price_inr INT,
 source_url NVARCHAR(max),
 notes NVARCHAR(max),
 pack_size_l float
);

BULK INSERT dim.part_prices
FROM "D:\Documents\Data Analysis Projects\VIO and Aftermarket Sales\Final Data\dim_part_prices_v8_clean.csv"
WITH (
 FORMAT = 'CSV',
 FIELDQUOTE = '"',
 FIRSTROW = 2,
 CODEPAGE = '65001',
 TABLOCK,
 ROWTERMINATOR = '0x0a'
);

--SELECT*
--FROM dim.part_prices

--Check 1: Months per financial year
SELECT 
CASE
 WHEN MONTH([date])>=4 THEN YEAR([date])+1
 ELSE YEAR([date])
END AS fy,
COUNT(DISTINCT [date])
FROM stg.vahan_maker
GROUP BY CASE
 WHEN MONTH([date])>=4 THEN YEAR([date])+1
 ELSE YEAR([date])
END
ORDER BY fy;

--Check 2: Haryana anomaly in maker file
SELECT [date], SUM(registrations) AS regs
FROM stg.vahan_maker
WHERE state_name = 'Haryana'
GROUP BY [date]
ORDER BY [date];


--Making helper tables
CREATE TABLE dim.fy(fy INT PRIMARY KEY);
INSERT dim.fy VALUES (2023),(2024),(2025),(2026)
--SELECT*
--FROM dim.fy

GO
CREATE VIEW dim.survival AS
SELECT CAST([key] AS INT) AS age, [value] AS survival_share
FROM dim.assumption WHERE assumption_type='survival';
GO
--SELECT*
--FROM dim.survival

--registrations by maker group, state, FY(Haryana excluded, Tata CV excluded)
SELECT
CASE 
 WHEN MONTH(v.[date])>=4 THEN YEAR(v.[date])+1
 ELSE YEAR(v.[date])
END AS fy,
v.state_name,m.maker_group, SUM(v.registrations) AS regs
INTO fact.reg_maker_state_fy
FROM stg.vahan_maker v
 JOIN dim.maker_map m ON m.vahan_name = v.registration_type AND m.include_flag = 1
 WHERE v.state_name <> 'Haryana' AND v.[date] BETWEEN '2022-04-01' AND '2026-03-31'
GROUP BY 
 CASE
  WHEN MONTH(v.[date])>=4 THEN YEAR(v.[date])+1
  ELSE YEAR(v.[date])
 END,
v.state_name, m.maker_group;
--SELECT TOP 100*
--FROM fact.reg_maker_state_fy

--Vahan registrations vs sales denominators (targeting ratios between 0.85-1 for every maker)
SELECT r.fy, r.maker_group, SUM(r.regs) AS vahan_regs, t.sales_total,
1.0*SUM(r.regs)/t.sales_total AS ratio
FROM fact.reg_maker_state_fy AS r
 JOIN (SELECT DISTINCT CAST (RIGHT(fy,4)AS INT) AS fy, maker_group, maker_total_sales AS sales_total
 FROM stg.model_sales) t on t.maker_group=r.maker_group AND t.fy=r.fy
GROUP BY r.fy, r.maker_group, t.sales_total
ORDER BY r.maker_group, r.fy; 

--Model share of its maker (all fuels)
GO
CREATE VIEW dim.model_share AS 
SELECT CAST(RIGHT(fy,4)AS INT) AS fy, maker_group, proxy_vehicle as sales_model,
1.0*units_all_fuels/NULLIF(maker_total_sales,0) AS share
FROM stg.model_sales;
GO
--SELECT*
--FROM dim.model_share

--Estimated registrations per model, state, FY
SELECT r.fy, r.state_name, s.sales_model, r.regs*s.share as est_regs
INTO fact.reg_model_state_fy
FROM fact.reg_maker_state_fy as r
 JOIN dim.model_share AS s ON s.maker_group = r.maker_group AND s.fy = r.fy;
--SELECT TOP 100*
--FROM fact.reg_model_state_fy

--Splitting each model across the powertrains I have service data for
SELECT r.fy, r.state_name, v.schedule_vehicle, v.powertrain,
r.est_regs * a.[value] AS vehicles_new
INTO fact.reg_vehicle_state_fy
FROM fact.reg_model_state_fy AS r
 JOIN dim.vehicle v ON v.sales_model = r.sales_model
 JOIN dim.assumption a ON a.assumption_type = 'fuel_split'
 AND a.sales_model_or_vehicle = r.sales_model AND a.powertrain = v.powertrain
 AND a.[key] = CAST(r.fy AS VARCHAR(4));
--SELECT TOP 100*
--FROM fact.reg_vehicle_state_fy

--Check4: fuel shares must not exceed 1 for each model and FY 
--(any remainder is treated as out of scope, e.g. Creta petrol)
SELECT sales_model_or_vehicle, [key] AS fy, SUM([value]) AS total_share
FROM dim.assumption
WHERE assumption_type = 'fuel_split'
GROUP BY sales_model_or_vehicle, [key]
HAVING SUM([value])>1.001;

--vehicles in operation by cohort (only cars registered after Apr 2022)
SELECT y.fy AS year_fy, c.fy as cohort_fy, y.fy-c.fy AS age_yrs, c.state_name,
c.schedule_vehicle, c.powertrain, c.vehicles_new * sv.survival_share AS	vehicles
INTO fact.vio
FROM fact.reg_vehicle_state_fy AS c
 JOIN dim.fy AS y ON y.fy>=c.fy
 JOIN dim.survival sv ON sv.age = y.fy-c.fy;
--SELECT TOP 100* 
--FROM fact.vio 
--ORDER BY age_yrs DESC

--parts demand. 'Clean' actions are skipped (no part cost).
--Interval in years = whichever of the km or month limits is reached first.
--Events in a year = FLOOR(age_end/interval) - FLOOR(age_start/interval)
GO
CREATE VIEW fact.v_demand AS
WITH base AS (
 SELECT o.year_fy, o.cohort_fy, o.age_yrs, o.state_name, o.schedule_vehicle, o.powertrain,
 o.vehicles, s.component_key, p.unit_price_inr/COALESCE(p.pack_size_l,1.0) as unit_cost,
 q.[value] AS qty, km.[value] AS annual_km, s.interval_km, s.interval_months, 
 CASE
  WHEN o.age_yrs = 0 THEN 0.0
  ELSE o.age_yrs-0.5
END AS age_start,
o.age_yrs+0.5 as age_end
FROM fact.vio o
 JOIN dim.vehicle AS dv ON dv.schedule_vehicle = o.schedule_vehicle AND dv.powertrain = o.powertrain
 JOIN dim.service_schedule s ON s.proxy_vehicle = o.schedule_vehicle AND s.powertrain = o.powertrain
 JOIN dim.part_prices p ON p.proxy_vehicle = s.proxy_vehicle AND p.component_key = s.component_key
 JOIN dim.assumption q on q.assumption_type = 'qty_per_event' AND q.sales_model_or_vehicle = s.proxy_vehicle
 AND q.powertrain = s.powertrain AND q.[key] = s.component_key
 JOIN dim.assumption km on km.assumption_type = 'annual_km' AND km.sales_model_or_vehicle = dv.sales_model
 WHERE s.action_type <> 'Clean'
),
t AS (
 SELECT*,
 CASE 
  WHEN interval_km IS NULL AND interval_months IS NULL
  THEN NULL
  WHEN interval_months IS NULL 
  THEN interval_km/annual_km
  WHEN interval_km IS NULL
  THEN interval_months/12.0
  WHEN interval_km/annual_km < interval_months/12.0
  THEN interval_km/annual_km
  ELSE interval_months/12.0
 END AS interval_yrs
 FROM base
)
SELECT year_fy, cohort_fy, age_yrs, state_name, schedule_vehicle, powertrain, component_key, vehicles,
FLOOR(age_end/interval_yrs) - FLOOR(age_start/interval_yrs) AS events_per_vehicle,
vehicles * (FLOOR(age_end/interval_yrs) - FLOOR(age_start/interval_yrs)) * qty AS units,
vehicles * (FLOOR(age_end/interval_yrs) - FLOOR(age_start/interval_yrs)) * qty * unit_cost AS cost_inr
FROM t
WHERE interval_yrs IS NOT NULL;
GO

--SELECT TOP 100*
--FROM fact.v_demand
--ORDER BY age_yrs DESC

--Check 5: rows silently dropped by the joins above (missing qty, km, price or fuel share)
SELECT s.proxy_vehicle, s.powertrain, s.component_key
FROM dim.service_schedule s
 LEFT JOIN dim.part_prices p ON p.proxy_vehicle = s.proxy_vehicle AND p.component_key = s.component_key
 LEFT JOIN dim.assumption q ON q.assumption_type = 'qty_per_event' AND q.sales_model_or_vehicle = s.proxy_vehicle
 AND q.powertrain = s.powertrain AND q.[key] = s.component_key
WHERE s.action_type <> 'Clean' AND (p.unit_price_inr IS NULL OR q.[value] IS NULL);

--cost per vehicle per 100,000 km
GO
CREATE VIEW fact.v_cost_per_100k as
SELECT s.proxy_vehicle, s.powertrain,
SUM(100000.0 / s.interval_km * q.[value] * p.unit_price_inr / COALESCE(p.pack_size_l, 1.0))
AS cost_inr_per_100k_km
FROM dim.service_schedule s
 JOIN dim.part_prices p ON p.proxy_vehicle = s.proxy_vehicle AND p.component_key = s.component_key
 JOIN dim.assumption q ON q.assumption_type = 'qty_per_event' AND q.sales_model_or_vehicle = s.proxy_vehicle
 AND q.powertrain = s.powertrain AND q.[key] = s.component_key
WHERE s.action_type <> 'Clean' AND s.interval_km IS NOT NULL
GROUP BY s.proxy_vehicle, s.powertrain;
GO

SELECT*
FROM fact.v_cost_per_100k
--ORDER BY cost_inr_per_100k_km DESC

--Acma scale check
SELECT d.year_fy, SUM(d.cost_inr)/1e7 AS modelled_inr_cr, a.acma_aftermarket_inr_cr,
100.0 * (SUM(d.cost_inr)/1e7)/a.acma_aftermarket_inr_cr AS pct_of_acma
FROM fact.v_demand AS d
 JOIN dim.acma_aftermarket AS a ON CAST(RIGHT(fy,4)AS INT) = d.year_fy
GROUP BY d.year_fy, a.acma_aftermarket_inr_cr
ORDER BY d.year_fy;

--Demand by year model component
SELECT
year_fy, schedule_vehicle, powertrain, component_key, SUM(units) as total_units,
SUM(cost_inr) AS total_cost_inr
FROM fact.v_demand
GROUP BY year_fy, schedule_vehicle, powertrain, component_key
ORDER BY year_fy, schedule_vehicle, powertrain, component_key;
    
--Demand by year state
SELECT year_fy, state_name, SUM(units) AS total_units, SUM(cost_inr) AS total_cost_inr
FROM fact.v_demand
GROUP BY year_fy, state_name
ORDER BY year_fy, state_name;
    
--Vio by year model
SELECT o.year_fy,dv.sales_model, o.schedule_vehicle, o.powertrain,
SUM(o.vehicles) AS total_vehicles    
FROM fact.vio AS o
 LEFT JOIN dim.vehicle AS dv ON dv.schedule_vehicle = o.schedule_vehicle
 AND dv.powertrain = o.powertrain
GROUP BY o.year_fy, dv.sales_model, o.schedule_vehicle, o.powertrain
ORDER BY o.year_fy, dv.sales_model, o.schedule_vehicle, o.powertrain;

--Fleet by year and cohort
SELECT year_fy, cohort_fy, age_yrs, state_name, schedule_vehicle, powertrain,
SUM(vehicles) AS vehicles
FROM fact.vio
GROUP BY year_fy, cohort_fy, age_yrs, state_name, schedule_vehicle, powertrain; 
    
--Demand by age
SELECT year_fy, cohort_fy, age_yrs, schedule_vehicle, powertrain, component_key,
SUM(units)    AS total_units,
SUM(cost_inr) AS total_cost_inr
FROM fact.v_demand
GROUP BY year_fy, cohort_fy, age_yrs, schedule_vehicle, powertrain, component_key
ORDER BY year_fy, cohort_fy, schedule_vehicle, component_key;

--Demand
SELECT year_fy, cohort_fy, age_yrs, state_name, schedule_vehicle, powertrain, component_key,
SUM(units)    AS total_units,
SUM(cost_inr) AS total_cost_inr
FROM fact.v_demand
GROUP BY year_fy, cohort_fy, age_yrs, state_name, schedule_vehicle, powertrain, component_key;