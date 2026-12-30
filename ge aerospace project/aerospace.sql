CREATE DATABASE AEROMAINTAINANCEDB;

USE AEROMAINTAINANCEDB;

CREATE TABLE dbo.engine_rul_predictions(
unitid int not null primary key,
cycle int not null,
rul_true_capped float not null,
rul_pred float not null,
risk_tier varchar(20) not null,
abs_error as abs(rul_true_capped - rul_pred)PERSISTED
);

USE AEROMAINTAINANCEDB;

CREATE TABLE dbo.stg_rul_predictions (
unit_id INT,
cycle  INT,
RUL_true_capped FLOAT,
RUL_pred FLOAT,
risk_tier VARCHAR(20)
);

BULK INSERT dbo.stg_rul_predictions
FROM 'C:\Users\shubh\OneDrive\Desktop\ge aerospace data\processed\fd001_fleet_predictions.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

INSERT INTO dbo.engine_rul_predictions (unitid, cycle, RUL_true_capped, RUL_pred, risk_tier)
SELECT unit_id, cycle, RUL_true_capped, RUL_pred, risk_tier
FROM dbo.stg_rul_predictions;

SELECT COUNT(*) AS total_engines FROM dbo.engine_rul_predictions;

SELECT risk_tier, COUNT(*) AS engine_count, ROUND(AVG(RUL_pred), 1) AS avg_pred_rul
FROM dbo.engine_rul_predictions
GROUP BY risk_tier
ORDER BY avg_pred_rul ASC;

