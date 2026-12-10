# Stroke Risk Factor Analysis

An analysis of 5,110 patient records to find which characteristics are linked to higher stroke rates, and to check whether apparent risk factors are partly explained by age.

**Tools:** SQL (SQLite), Excel
 **Full report:** [report.pdf](https://claude.ai/chat/report.pdf)

------

## Key Findings

**1. Age is the strongest factor.** The stroke rate rises from 0.4% for patients under 45 to 5.2% for ages 45-64 and 15.5% for ages 65+.

<img src="image/figure1_age.png" alt="Stroke rate by age group" width="600">

**2. Hypertension is linked to stroke, but age explains part of the difference.** Overall, patients with hypertension had a stroke rate 3.3 times higher (13.3% vs. 4.0%). Within the same age group, the gap shrinks to about 1.5 times (for example, 21.7% vs. 13.7% among patients 65+).

<img src="image/figure2_hypertension.png" alt="Stroke rate by hypertension within each age group" width="600">

**3. Heart disease is also linked to stroke.** Patients with heart disease had a stroke rate of 17.0%, compared with 4.2% for those without. This comparison was not adjusted for age.

**4. Stroke patients had higher glucose levels.** Glucose levels were right-skewed, so medians were compared: 105.2 mg/dL for stroke patients vs. 91.5 mg/dL for others.

<img src="image/figure3_glucose.png" alt="Median glucose level" width="600">

**5. The smoking pattern reflects age.** Former smokers had the highest stroke rate (8.1%), but they were also the oldest group (mean age 55.9 vs. 46.9-48.4 for the others). The data cannot show a direct effect of smoking.

------

## Data

- **Source:** [Kaggle Stroke Prediction Dataset](https://www.kaggle.com/datasets/fedesoriano/stroke-prediction-dataset) (public, anonymized)
- **Size:** 5,110 records, 12 fields
- **Outcome:** 249 patients (4.9%) had a stroke

## Data Cleaning

Every column was checked for missing values, data types, valid categories, value ranges, logical consistency and duplicates (see [`sql/01_data_quality_checks.sql`](https://claude.ai/chat/sql/01_data_quality_checks.sql)).

| Issue                                       | Records | Action                         |
| ------------------------------------------- | ------- | ------------------------------ |
| BMI recorded as "N/A"                       | 201     | Set to NULL                    |
| Implausible BMI (> 70, or < 12 for ages 2+) | 6       | Set to NULL                    |
| Gender recorded as "Other"                  | 1       | Removed (too small to analyze) |
| Smoking status "Unknown"                    | 1,544   | Kept as its own category       |
| Inconsistent work type labels               | —       | Standardized                   |

Final dataset: **5,109 records**. No duplicate records were found.

## Project Structure

```
stroke-analysis/
├── README.md
├── report.pdf                       One-page report with figures
├── data/
│   ├── healthcare-dataset-stroke-data.csv   Raw data
│   └── stroke_clean.csv                     Cleaned data
├── sql/
│   ├── 01_data_quality_checks.sql   Data quality checks, with results
│   ├── 02_cleaning.sql              Builds the cleaned table and verifies it
│   └── 03_analysis.sql              Analysis questions, with results
├── excel/
│   └── stroke_analysis.xlsx         Descriptive statistics and charts
└── images/                          Charts used in this README
```

## How to Reproduce

1. Import `data/healthcare-dataset-stroke-data.csv` into SQLite (for example, with DB Browser for SQLite) as a table named `stroke`.
2. Run the scripts in `sql/` in order: `01`, `02`, `03`.
3. Open `excel/stroke_analysis.xlsx` to see the descriptive statistics and charts.

## Limitations

- **Small number of stroke cases (249):** rates for small subgroups are unstable.
- **Association, not causation:** this is an observational dataset.
- **Missing data:** smoking status was unknown for 21% of patients aged 16+, and BMI was missing for 4% of patients.
- **Undocumented data source:** the dataset's origin and collection method are not documented.

## Next Steps

- Build an interactive Power BI dashboard.

------

**Author:** Qi Huang
