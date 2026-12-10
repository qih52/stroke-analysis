-- =====================================================
-- Stroke Data Analysis: Data Cleaning
-- Input: stroke (5,110 rows) -> Output: stroke_clean
-- =====================================================

DROP TABLE IF EXISTS stroke_clean;

CREATE TABLE stroke_clean AS
SELECT
    id,
    gender,
    CAST(age AS REAL) AS age,
    CASE
        WHEN age < 45 THEN '0-44'
        WHEN age < 65 THEN '45-64'
        ELSE '65+'
    END AS age_group,
    hypertension,
    heart_disease,
    ever_married,
    CASE work_type
        WHEN 'children'     THEN 'Children'
        WHEN 'Govt_job'     THEN 'Government'
        WHEN 'Never_worked' THEN 'Never worked'
        ELSE work_type
    END AS work_type,
    Residence_type AS residence_type,
    CAST(avg_glucose_level AS REAL) AS avg_glucose_level,
    CASE
        WHEN bmi = 'N/A'                          THEN NULL
        WHEN CAST(bmi AS REAL) > 70               THEN NULL
        WHEN CAST(bmi AS REAL) < 12 AND age >= 2  THEN NULL
        ELSE CAST(bmi AS REAL)
    END AS bmi,
    smoking_status,
    stroke
FROM stroke
WHERE gender <> 'Other';

-- =====================================================
-- Verification
-- =====================================================

-- V1. Row count (expected: 5,109)
-- Result : 5109 - ok
SELECT COUNT(*) FROM stroke_clean;

-- V2. NULL bmi count (expected: about 207 = 201 'N/A' + 6 outliers)
-- Result : 207 - ok
SELECT COUNT(*) FROM stroke_clean WHERE bmi IS NULL;

-- V3. bmi range (expected: 10.3 to 70 or below)
-- Result: 10.3 , 66.8 - ok
SELECT MIN(bmi), MAX(bmi) FROM stroke_clean;

-- V4. work_type labels standardized
-- Result: ok
SELECT work_type, COUNT(*) FROM stroke_clean GROUP BY 1;
