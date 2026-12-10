-- =====================================================
-- Stroke Data Analysis: Data Quality Checks
-- Dataset: Kaggle Stroke Prediction Dataset
-- Raw table: stroke (5,110 rows)
-- =====================================================


-- =====================================================
-- Check 1: Missing values in every column
-- Empty strings, 'N/A' and 'Unknown' are counted as missing.
-- Result: bmi = 201, smoking_status = 1,544, all other columns = 0.
-- =====================================================
SELECT
    SUM(gender IS NULL OR TRIM(gender) = '')                         AS gender_missing,
    SUM(age IS NULL OR TRIM(age) = '')                               AS age_missing,
    SUM(hypertension IS NULL OR TRIM(hypertension) = '')             AS hypertension_missing,
    SUM(heart_disease IS NULL OR TRIM(heart_disease) = '')           AS heart_disease_missing,
    SUM(ever_married IS NULL OR TRIM(ever_married) = '')             AS married_missing,
    SUM(work_type IS NULL OR TRIM(work_type) = '')                   AS work_type_missing,
    SUM(Residence_type IS NULL OR TRIM(Residence_type) = '')         AS residence_missing,
    SUM(avg_glucose_level IS NULL OR TRIM(avg_glucose_level) = '')   AS glucose_missing,
    SUM(bmi IS NULL OR TRIM(bmi) = '' OR bmi = 'N/A')                AS bmi_missing,
    SUM(smoking_status IS NULL OR TRIM(smoking_status) = ''
        OR smoking_status = 'Unknown')                               AS smoking_unknown,
    SUM(stroke IS NULL OR TRIM(stroke) = '')                         AS stroke_missing
FROM stroke;


-- =====================================================
-- Check 2: Data types of numeric columns
-- Result: age = 4,995 integer + 115 real; avg_glucose_level = 5,110 real;
--         bmi = 5,110 text (because of 'N/A' values).
-- =====================================================
SELECT 'age' AS col, typeof(age) AS type, COUNT(*) AS n FROM stroke GROUP BY 2
UNION ALL
SELECT 'avg_glucose_level', typeof(avg_glucose_level), COUNT(*) FROM stroke GROUP BY 2
UNION ALL
SELECT 'bmi', typeof(bmi), COUNT(*) FROM stroke GROUP BY 2;

-- 2a. Which ages are stored as decimals?
-- Result: all 115 are below 2 and are multiples of ~0.08 (about one month).
-- Conclusion: infant ages recorded in months. Kept as valid.
SELECT age, COUNT(*) AS n
FROM stroke
WHERE typeof(age) = 'real'
GROUP BY age
ORDER BY age;

-- 2b. Are all non-'N/A' bmi values valid numbers?
-- Result: no rows. Conclusion: bmi can be safely cast to REAL after 'N/A' -> NULL.
SELECT bmi, COUNT(*) AS n
FROM stroke
WHERE bmi <> 'N/A' AND (bmi GLOB '*[^0-9.]*' OR TRIM(bmi) = '' OR bmi LIKE '%.%.%')
GROUP BY bmi;


-- =====================================================
-- Check 3: Categorical values (spelling, case, rare categories)
-- Result: every column sums to 5,110.
--   gender: Female 2,994 / Male 2,115 / Other 1
--   ever_married: Yes 3,353 / No 1,757
--   work_type: Private 2,925 / Self-employed 819 / children 687 / Govt_job 657 / Never_worked 22
--   Residence_type: Urban 2,596 / Rural 2,514
--   smoking_status: never smoked 1,892 / Unknown 1,544 / formerly smoked 885 / smokes 789
-- Conclusion: drop gender 'Other' (1 row, too small to analyze);
--             standardize work_type labels for reporting;
--             note Never_worked as a small group (n = 22).
-- =====================================================
SELECT 'gender' AS col, gender AS value, COUNT(*) AS n FROM stroke GROUP BY 2
UNION ALL
SELECT 'ever_married', ever_married, COUNT(*) FROM stroke GROUP BY 2
UNION ALL
SELECT 'work_type', work_type, COUNT(*) FROM stroke GROUP BY 2
UNION ALL
SELECT 'Residence_type', Residence_type, COUNT(*) FROM stroke GROUP BY 2
UNION ALL
SELECT 'smoking_status', smoking_status, COUNT(*) FROM stroke GROUP BY 2;


-- =====================================================
-- Check 4: Binary columns contain only 0 and 1
-- Result: only 0/1 values; combinations sum to 5,110.
--         Total stroke cases = 249 (4.9% of patients).
-- =====================================================
SELECT hypertension, heart_disease, stroke, COUNT(*) AS n
FROM stroke
GROUP BY 1, 2, 3;


-- =====================================================
-- Check 5: Numeric ranges and outliers
-- =====================================================

-- 5a. Age and glucose ranges
-- Result: age 0.08-82; avg_glucose_level : 55.12-271.74. Both plausible.
SELECT
    MIN(age), MAX(age),
    MIN(avg_glucose_level), MAX(avg_glucose_level)
FROM stroke;

-- 5b. Extreme bmi values (below 12 or above 60)
-- Result: 16 records, all with stroke = 0.
--   - 1 infant (age 1.24) with bmi 10.3: kept (infant BMI ranges differ from adults).
--   - 2 adults with bmi 11.3 and 11.5: implausible -> set to NULL.
--   - 9 records with bmi 60-70: severe obesity, rare but possible -> kept.
--   - 4 records with bmi 71.9, 78, 92, 97.6: likely entry errors -> set to NULL.
-- Rule: bmi > 70, or bmi < 12 for patients aged 2+, is set to NULL (6 records).
SELECT id, age, gender, bmi, stroke
FROM stroke
WHERE bmi <> 'N/A' AND (CAST(bmi AS REAL) > 60 OR CAST(bmi AS REAL) < 12)
ORDER BY CAST(bmi AS REAL);


-- =====================================================
-- Check 6: Logical consistency between columns
-- =====================================================

-- 6a. Age range of work_type = 'children'
-- Result: age 0.08-16, 687 patients. Consistent.
SELECT MIN(age), MAX(age), COUNT(*) AS n
FROM stroke
WHERE work_type = 'children';

-- 6b. Unknown smoking status by age band
-- Result: under 16 -> 635 of 744 Unknown (85%); 16+ -> 909 of 4,366 Unknown (21%).
-- Conclusion: smoking analysis limited to patients aged 16+,
--             with 'Unknown' reported as its own category.
SELECT
    CASE WHEN age < 16 THEN 'under 16' ELSE '16+' END AS age_band,
    smoking_status,
    COUNT(*) AS n
FROM stroke
GROUP BY 1, 2
ORDER BY 1, 2;

-- 6c. Patients under 16 recorded as smokers or former smokers
-- Result: 22 patients, all aged 10-15. Plausible -> kept.
SELECT age, smoking_status, COUNT(*) AS n
FROM stroke
WHERE age < 16 AND smoking_status IN ('smokes', 'formerly smoked')
GROUP BY 1, 2
ORDER BY 1;

-- 6d. Patients under 16 recorded as married
-- Result: 0
SELECT age, ever_married, COUNT(*) AS n
FROM stroke
WHERE age < 16 AND ever_married = 'Yes'
GROUP BY 1, 2;


-- =====================================================
-- Check 7: Duplicates
-- =====================================================

-- 7a. Duplicate ids
-- Result: 0
SELECT id, COUNT(*) AS n
FROM stroke
GROUP BY id
HAVING COUNT(*) > 1;

-- 7b. Rows identical in every column except id
-- Result: 0
SELECT gender, age, hypertension, heart_disease, ever_married, work_type,
       Residence_type, avg_glucose_level, bmi, smoking_status, stroke, COUNT(*) AS n
FROM stroke
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
HAVING COUNT(*) > 1;