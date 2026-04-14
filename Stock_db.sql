
SELECT * FROM stocks_final;
ALTER TABLE stocks_final RENAME COLUMN "Date" TO date;
ALTER TABLE stocks_final RENAME COLUMN "Symbol" TO symbol;
ALTER TABLE stocks_final RENAME COLUMN "Company Name" TO company_name;
ALTER TABLE stocks_final RENAME COLUMN "Industry" TO industry;

-- DATA CLEANING (PostgreSQL level)
CREATE VIEW clean_data AS
SELECT DISTINCT *
FROM stocks_final;

-- DIMENSION TABLES (STAR SCHEMA 🔥)
CREATE VIEW dim_stock AS
SELECT DISTINCT
    "Symbol",
    "Company Name"
FROM clean_data;


-- Fact table 

CREATE VIEW fact_stock AS
SELECT
    "Date",
    "Symbol",
    "Open" AS open,
    "High" AS high,
    "Low" AS low,
    "Close" AS close,
    "Volume" AS volume,
    "Returns" AS returns,
    "Volatility" AS volatility
FROM clean_data;

-- Top Performers

DROP VIEW IF EXISTS vw_top_performers;

CREATE VIEW vw_top_performers AS
SELECT
    "Symbol",
    AVG(returns) AS avg_return
FROM fact_stock
GROUP BY "Symbol"
ORDER BY avg_return DESC;

-- High Volatility
CREATE VIEW vw_high_volatility AS
SELECT
    "Symbol",
    AVG(volatility) AS avg_volatility
FROM fact_stock
GROUP BY "Symbol"
ORDER BY avg_volatility DESC;


DROP VIEW IF EXISTS dim_sector;

CREATE VIEW dim_sector AS
SELECT DISTINCT
    "Symbol",
    "Industry"
FROM stocks_final;
-- Industry Analysis

DROP VIEW IF EXISTS vw_industry_analysis;

CREATE VIEW vw_industry_analysis AS
SELECT
    s."Industry",
    f."Symbol",
    AVG(f.close) AS avg_price,
    AVG(f.returns) AS avg_return
FROM fact_stock f
JOIN dim_sector s
ON f."Symbol" = s."Symbol"
GROUP BY s."Industry", f."Symbol";

-- Monthly Trend
DROP VIEW IF EXISTS vw_monthly_trend;

CREATE VIEW vw_monthly_trend AS
SELECT
    DATE_TRUNC('month', "Date") AS month,
    "Symbol",
    AVG(close) AS avg_price,
    SUM(volume) AS total_volume
FROM fact_stock
GROUP BY month, "Symbol"
ORDER BY month;

-- Monthly Trend Analysis
DROP VIEW IF EXISTS vw_monthly_trend;

CREATE VIEW vw_monthly_trend AS
SELECT
    DATE_TRUNC('month', "Date") AS month,
    "Symbol",
    AVG(close) AS avg_price,
    SUM(volume) AS total_volume
FROM fact_stock
GROUP BY month, "Symbol"
ORDER BY month;

-- Industry Performance (JOIN 🔥)

DROP VIEW IF EXISTS vw_industry_performance;

CREATE VIEW vw_industry_performance AS
SELECT
    d."Industry",
    f."Symbol",
    AVG(f.close) AS avg_price,
    AVG(f.returns) AS avg_return
FROM fact_stock f
JOIN dim_sector d
ON f."Symbol" = d."Symbol"
GROUP BY d."Industry", f."Symbol"
ORDER BY avg_return DESC;

-- 🏆 Top Volume Stocks
DROP VIEW IF EXISTS vw_top_volume;

CREATE VIEW vw_top_volume AS
SELECT
    "Symbol",
    SUM(volume) AS total_volume
FROM fact_stock
GROUP BY "Symbol"
ORDER BY total_volume DESC;

-- Daily Price Change Analysis
DROP VIEW IF EXISTS vw_price_change;

CREATE VIEW vw_price_change AS
SELECT
    "Date",
    "Symbol",
    close - open AS price_change,
    ((close - open) / open) * 100 AS pct_change
FROM fact_stock;

-- Risk vs Return (IMPORTANT 🔥)

DROP VIEW IF EXISTS vw_risk_return;

CREATE VIEW vw_risk_return AS
SELECT
    "Symbol",
    AVG(returns) AS avg_return,
    AVG(volatility) AS risk
FROM fact_stock
GROUP BY "Symbol";

-- Yearly Growth Trend
DROP VIEW IF EXISTS vw_yearly_trend;

CREATE VIEW vw_yearly_trend AS
SELECT
    EXTRACT(YEAR FROM "Date") AS year,
    "Symbol",
    AVG(close) AS avg_price
FROM fact_stock
GROUP BY year, "Symbol"
ORDER BY year;
