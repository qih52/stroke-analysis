-- =====================================================
-- Stroke Data Analysis: Analysis Questions
-- Table: stroke_clean (5,109 rows)
-- =====================================================

-- Q1. What is the overall stroke rate?
-- Result: 4.87%

SELECT count(*) AS patients,
	   SUM(stroke) AS strokes, 
	   ROUND(100.0 * SUM(stroke) / count(*), 2) AS stroke_rate_pct
FROM stroke_clean; 


-- Q2. How does the stroke rate change with age?
-- Result: 0-44: 0.39%, 45-64: 5.16%, 65+:15.48
SELECT age_group,
	   count(*) AS patients,
	   sum(stroke) AS strokes,
	   ROUND(100.0 * SUM(stroke) / count(*), 2) AS stroke_rate_pct
FROM stroke_clean
group by age_group
order by age_group; 

-- Q3a. Stroke rate by hypertension
-- Result: no hypertension 3.97% | hypertension 13.25% 
SELECT hypertension,
       COUNT(*) AS patients,
       SUM(stroke) AS strokes,
       ROUND(100.0 * SUM(stroke) / COUNT(*), 2) AS stroke_rate_pct
FROM stroke_clean
GROUP BY hypertension;

-- Q3b. Stroke rate by heart disease
-- Result:without heart_disease: 4.18% , has heart_disease: 17.03%
SELECT heart_disease, 
	   count(*) AS patients,
	   sum(stroke) AS strokes,
	   ROUND(100.0 * SUM(stroke) / count(*), 2) AS stroke_rate_pct
FROM stroke_clean
GROUP by heart_disease;

-- Q4. Average glucose and bmi: stroke vs. no stroke
-- Result: no stroke: glucose: 104.8	bmi: 28.8  age: 42.0
--         stroke : glucose: 132.5	bmi: 30.5  age: 67.7

SELECT stroke, 
	   count(*) AS patients,
	   ROUND(AVG(avg_glucose_level), 1) AS mean_glucose,
       ROUND(AVG(bmi), 1) AS mean_bmi,
       ROUND(AVG(age), 1) AS mean_age
FROM stroke_clean
GROUP BY stroke;	  

-- Q5. Stroke rate by smoking status (patients aged 16+ only)
-- Result:(age 16+): formerly smoked 8.09% (70/865), smokes 5.34% (42/786),
--   never smoked 4.99% (90/1,805), Unknown 4.95% (45/909).
SELECT smoking_status,
	   count(*) AS patients, 
	   sum(stroke) AS strokes,
	   ROUND(100.0 * SUM(stroke) / count(*), 2) AS stroke_rate_pct
FROM stroke_clean
WHERE age >= 16
GROUP BY smoking_status
ORDER by stroke_rate_pct DESC; 

-- Q6. Stroke rate by hypertension within each age group (controls for age)
-- Result: 0-44:  no HTN 0.36% (9/2,476)   | HTN 1.79% (1/56)  -> too few cases to interpret
--         45-64: no HTN 4.86% (65/1,338)  | HTN 7.08% (15/212)
--         65+:   no HTN 13.68% (109/797)  | HTN 21.74% (50/230)
-- Conclusion: within each age group, hypertension is still linked to a higher stroke rate,
--             but the gap (about 1.5x) is much smaller than the overall gap (3.3x).
--             Part of the overall difference is explained by age.
SELECT age_group,
       hypertension,
       COUNT(*) AS patients,
       SUM(stroke) AS strokes,
       ROUND(100.0 * SUM(stroke) / COUNT(*), 2) AS stroke_rate_pct
FROM stroke_clean
GROUP BY age_group, hypertension
ORDER BY age_group, hypertension;


-- Q7. Average age by smoking status (16+) — is age behind the smoking pattern?
-- Result:formerly smoked 55.9 (n=865) | never smoked 48.4 (n=1,805)
--        smokes 47.2 (n=786)          | Unknown 46.9 (n=909)
-- Conclusion: former smokers are 7-9 years older on average than the other groups,
--             which likely explains their higher stroke rate (8.09%).
SELECT smoking_status,
       COUNT(*) AS patients,
       ROUND(AVG(age), 1) AS mean_age
FROM stroke_clean
WHERE age >= 16
GROUP BY smoking_status
ORDER BY mean_age DESC;


