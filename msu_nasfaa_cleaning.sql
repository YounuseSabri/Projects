/*===============================================================================
 Project: MSU NASFAA Funding Gap Model - SQL Analytics Portfolio
 Author: Younuse Sabri
 Dataset: MSU_NASFAA_Funding_Gap_Model.xlsx
 Sheets Used:
   1) GradProf_loan limits  | 2,230 student records | 51 columns
   2) Parent PLUS           | 3,554 student records | 39 columns

 Purpose:
   This SQL project converts a financial-aid funding gap workbook into a structured
   analytics workflow. It cleans raw student loan model data, standardizes numeric
   and percentage fields, creates reusable reporting views, and identifies students
   and program groups most affected by projected federal loan-limit changes.

 Resume/GitHub Value:
   - Demonstrates SQL data cleaning, financial modeling analytics, risk segmentation,
     KPI reporting, and portfolio-ready documentation.
   - Uses staging tables, clean analytical views, summary queries, ranking logic,
     CASE statements, CTEs, window functions, and validation checks.

 SQL Dialect:
   SQLite-friendly SQL. If using PostgreSQL, replace date() formatting as needed.

 Suggested Workflow:
   1. Export each Excel sheet as CSV.
   2. Import GradProf_loan limits into table: raw_gradprof_loan_limits
   3. Import Parent PLUS into table: raw_parent_plus
   4. Run this script after import.
===============================================================================*/


/*===============================================================================
  SECTION 1: OPTIONAL RAW TABLE TEMPLATES
  -------------------------------------------------------------------------------
  Use these CREATE TABLE statements if your SQL tool requires you to create tables
  before importing CSV files. Because the source workbook contains long headers,
  the staging tables use clean snake_case column names.
===============================================================================*/

DROP TABLE IF EXISTS raw_gradprof_loan_limits;
CREATE TABLE raw_gradprof_loan_limits (
    student_id TEXT,
    unsub_borrowed_2025_26 TEXT,
    grad_plus_borrowed_2025_26 TEXT,
    total_sub_unsub_gradprof_to_date TEXT,
    aggregate_sub_unsub_outstanding_balance TEXT,
    total_sub_unsub_gradplus_all_programs TEXT,
    additional_heal_eligibility TEXT,
    first_enrolled_date TEXT,
    first_direct_loan_disbursement_date TEXT,
    program_length_years TEXT,
    portion_completed_years TEXT,
    grad_or_professional_program TEXT,
    enrollment_intensity_pct TEXT,
    estimated_annual_coa_increase_pct TEXT,
    remaining_time_full_time_years TEXT,
    limited_exception_by_dates TEXT,
    total_2025_26_unsub_gradplus TEXT,
    limited_exception_year_1 TEXT,
    remaining_time_year_1 TEXT,
    max_unsub_eligibility_year_1 TEXT,
    unsub_aggregate_limit_year_1 TEXT,
    unsub_lifetime_limit_year_1 TEXT,
    estimated_unsub_2026_27 TEXT,
    estimated_gradplus_2026_27 TEXT,
    estimated_combined_year_1 TEXT,
    funding_gap_year_1 TEXT,
    limited_exception_year_2 TEXT,
    remaining_time_year_2 TEXT,
    max_unsub_eligibility_year_2 TEXT,
    unsub_aggregate_limit_year_2 TEXT,
    unsub_lifetime_limit_year_2 TEXT,
    estimated_unsub_2027_28 TEXT,
    estimated_gradplus_2027_28 TEXT,
    estimated_combined_year_2 TEXT,
    funding_gap_year_2 TEXT,
    limited_exception_year_3 TEXT,
    remaining_time_year_3 TEXT,
    max_unsub_eligibility_year_3 TEXT,
    unsub_aggregate_limit_year_3 TEXT,
    unsub_lifetime_limit_year_3 TEXT,
    estimated_unsub_2028_29 TEXT,
    estimated_gradplus_2028_29 TEXT,
    estimated_combined_year_3 TEXT,
    funding_gap_year_3 TEXT,
    remaining_time_year_4 TEXT,
    max_unsub_eligibility_year_4 TEXT,
    unsub_aggregate_limit_year_4 TEXT,
    unsub_lifetime_limit_year_4 TEXT,
    estimated_unsub_2029_30 TEXT,
    funding_gap_year_4 TEXT,
    total_funding_gap_4yr TEXT
);

DROP TABLE IF EXISTS raw_parent_plus;
CREATE TABLE raw_parent_plus (
    student_id TEXT,
    pplus_borrowed_2025_26 TEXT,
    pplus_borrowed_to_date TEXT,
    first_enrolled_date TEXT,
    first_direct_loan_disbursement_date TEXT,
    program_length_years TEXT,
    portion_completed_years TEXT,
    enrollment_intensity_pct TEXT,
    estimated_annual_coa_increase_pct TEXT,
    remaining_time_years TEXT,
    limited_exception_flag TEXT,
    remaining_pplus_aggregate_after_2025_26 TEXT,
    limited_exception_year_1 TEXT,
    remaining_time_year_1 TEXT,
    max_annual_pplus_year_1 TEXT,
    pplus_aggregate_limit_year_1 TEXT,
    estimated_pplus_2026_27 TEXT,
    funding_gap_year_1 TEXT,
    remaining_pplus_aggregate_after_year_1 TEXT,
    limited_exception_year_2 TEXT,
    remaining_time_year_2 TEXT,
    max_annual_pplus_year_2 TEXT,
    pplus_aggregate_limit_year_2 TEXT,
    estimated_pplus_2027_28 TEXT,
    funding_gap_year_2 TEXT,
    remaining_pplus_aggregate_after_year_2 TEXT,
    limited_exception_year_3 TEXT,
    remaining_time_year_3 TEXT,
    max_annual_pplus_year_3 TEXT,
    pplus_aggregate_limit_year_3 TEXT,
    estimated_pplus_2028_29 TEXT,
    funding_gap_year_3 TEXT,
    remaining_pplus_aggregate_after_year_3 TEXT,
    remaining_time_year_4 TEXT,
    max_annual_pplus_year_4 TEXT,
    pplus_aggregate_limit_year_4 TEXT,
    estimated_pplus_2029_30 TEXT,
    funding_gap_year_4 TEXT,
    total_funding_gap_4yr TEXT
);


/*===============================================================================
  SECTION 2: DATA QUALITY CHECKS
===============================================================================*/

-- Count total rows and unique students in each raw table.
SELECT
    'Grad/Professional' AS dataset,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT student_id) AS unique_students,
    COUNT(*) - COUNT(DISTINCT student_id) AS duplicate_student_rows
FROM raw_gradprof_loan_limits
UNION ALL
SELECT
    'Parent PLUS' AS dataset,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT student_id) AS unique_students,
    COUNT(*) - COUNT(DISTINCT student_id) AS duplicate_student_rows
FROM raw_parent_plus;

-- Identify missing or invalid student IDs.
SELECT 'Grad/Professional' AS dataset, COUNT(*) AS missing_or_invalid_student_ids
FROM raw_gradprof_loan_limits
WHERE student_id IS NULL OR TRIM(student_id) = '' OR student_id NOT LIKE 'M%'
UNION ALL
SELECT 'Parent PLUS' AS dataset, COUNT(*) AS missing_or_invalid_student_ids
FROM raw_parent_plus
WHERE student_id IS NULL OR TRIM(student_id) = '' OR student_id NOT LIKE 'M%';


/*===============================================================================
  SECTION 3: CLEAN ANALYTICAL VIEWS
  -------------------------------------------------------------------------------
  These views convert text values into usable numeric fields. They also create
  risk tiers that make the results easier to explain on a resume, dashboard, or
  GitHub README.
===============================================================================*/

DROP VIEW IF EXISTS vw_gradprof_clean;
CREATE VIEW vw_gradprof_clean AS
SELECT
    TRIM(student_id) AS student_id,
    CAST(REPLACE(unsub_borrowed_2025_26, ',', '') AS REAL) AS unsub_borrowed_2025_26,
    CAST(REPLACE(grad_plus_borrowed_2025_26, ',', '') AS REAL) AS grad_plus_borrowed_2025_26,
    CAST(REPLACE(total_sub_unsub_gradprof_to_date, ',', '') AS REAL) AS total_sub_unsub_gradprof_to_date,
    CAST(REPLACE(aggregate_sub_unsub_outstanding_balance, ',', '') AS REAL) AS aggregate_sub_unsub_outstanding_balance,
    CAST(REPLACE(total_sub_unsub_gradplus_all_programs, ',', '') AS REAL) AS total_sub_unsub_gradplus_all_programs,
    CAST(REPLACE(additional_heal_eligibility, ',', '') AS REAL) AS additional_heal_eligibility,
    date(first_enrolled_date) AS first_enrolled_date,
    date(first_direct_loan_disbursement_date) AS first_direct_loan_disbursement_date,
    CAST(program_length_years AS REAL) AS program_length_years,
    CAST(portion_completed_years AS REAL) AS portion_completed_years,
    TRIM(grad_or_professional_program) AS grad_or_professional_program,
    CAST(REPLACE(enrollment_intensity_pct, '%', '') AS REAL) / 100.0 AS enrollment_intensity_rate,
    CAST(REPLACE(estimated_annual_coa_increase_pct, '%', '') AS REAL) AS estimated_annual_coa_increase_rate,
    CAST(remaining_time_full_time_years AS REAL) AS remaining_time_full_time_years,
    TRIM(limited_exception_by_dates) AS limited_exception_by_dates,
    CAST(REPLACE(total_2025_26_unsub_gradplus, ',', '') AS REAL) AS total_2025_26_unsub_gradplus,
    CAST(REPLACE(funding_gap_year_1, ',', '') AS REAL) AS funding_gap_year_1,
    CAST(REPLACE(funding_gap_year_2, ',', '') AS REAL) AS funding_gap_year_2,
    CAST(REPLACE(funding_gap_year_3, ',', '') AS REAL) AS funding_gap_year_3,
    CAST(REPLACE(funding_gap_year_4, ',', '') AS REAL) AS funding_gap_year_4,
    CAST(REPLACE(total_funding_gap_4yr, ',', '') AS REAL) AS total_funding_gap_4yr,
    CASE
        WHEN CAST(REPLACE(total_funding_gap_4yr, ',', '') AS REAL) >= 75000 THEN 'Critical Gap: $75K+'
        WHEN CAST(REPLACE(total_funding_gap_4yr, ',', '') AS REAL) >= 50000 THEN 'High Gap: $50K-$74,999'
        WHEN CAST(REPLACE(total_funding_gap_4yr, ',', '') AS REAL) >= 25000 THEN 'Moderate Gap: $25K-$49,999'
        WHEN CAST(REPLACE(total_funding_gap_4yr, ',', '') AS REAL) > 0 THEN 'Low Gap: Under $25K'
        ELSE 'No Projected Gap'
    END AS funding_gap_risk_tier
FROM raw_gradprof_loan_limits;

DROP VIEW IF EXISTS vw_parent_plus_clean;
CREATE VIEW vw_parent_plus_clean AS
SELECT
    TRIM(student_id) AS student_id,
    CAST(REPLACE(pplus_borrowed_2025_26, ',', '') AS REAL) AS pplus_borrowed_2025_26,
    CAST(REPLACE(pplus_borrowed_to_date, ',', '') AS REAL) AS pplus_borrowed_to_date,
    date(first_enrolled_date) AS first_enrolled_date,
    date(first_direct_loan_disbursement_date) AS first_direct_loan_disbursement_date,
    CAST(program_length_years AS REAL) AS program_length_years,
    CAST(portion_completed_years AS REAL) AS portion_completed_years,
    CAST(REPLACE(enrollment_intensity_pct, '%', '') AS REAL) / 100.0 AS enrollment_intensity_rate,
    CAST(REPLACE(estimated_annual_coa_increase_pct, '%', '') AS REAL) AS estimated_annual_coa_increase_rate,
    CAST(remaining_time_years AS REAL) AS remaining_time_years,
    TRIM(limited_exception_flag) AS limited_exception_flag,
    CAST(REPLACE(remaining_pplus_aggregate_after_2025_26, ',', '') AS REAL) AS remaining_pplus_aggregate_after_2025_26,
    CAST(REPLACE(funding_gap_year_1, ',', '') AS REAL) AS funding_gap_year_1,
    CAST(REPLACE(funding_gap_year_2, ',', '') AS REAL) AS funding_gap_year_2,
    CAST(REPLACE(funding_gap_year_3, ',', '') AS REAL) AS funding_gap_year_3,
    CAST(REPLACE(funding_gap_year_4, ',', '') AS REAL) AS funding_gap_year_4,
    CAST(REPLACE(total_funding_gap_4yr, ',', '') AS REAL) AS total_funding_gap_4yr,
    CASE
        WHEN CAST(REPLACE(total_funding_gap_4yr, ',', '') AS REAL) >= 75000 THEN 'Critical Gap: $75K+'
        WHEN CAST(REPLACE(total_funding_gap_4yr, ',', '') AS REAL) >= 50000 THEN 'High Gap: $50K-$74,999'
        WHEN CAST(REPLACE(total_funding_gap_4yr, ',', '') AS REAL) >= 25000 THEN 'Moderate Gap: $25K-$49,999'
        WHEN CAST(REPLACE(total_funding_gap_4yr, ',', '') AS REAL) > 0 THEN 'Low Gap: Under $25K'
        ELSE 'No Projected Gap'
    END AS funding_gap_risk_tier
FROM raw_parent_plus;


/*===============================================================================
  SECTION 4: EXECUTIVE KPI DASHBOARD QUERIES
===============================================================================*/

-- Overall funding exposure across both loan populations.
WITH combined AS (
    SELECT 'Grad/Professional' AS dataset, student_id, total_funding_gap_4yr
    FROM vw_gradprof_clean
    UNION ALL
    SELECT 'Parent PLUS' AS dataset, student_id, total_funding_gap_4yr
    FROM vw_parent_plus_clean
)
SELECT
    dataset,
    COUNT(*) AS students_analyzed,
    SUM(CASE WHEN total_funding_gap_4yr > 0 THEN 1 ELSE 0 END) AS students_with_projected_gap,
    ROUND(100.0 * SUM(CASE WHEN total_funding_gap_4yr > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_with_projected_gap,
    ROUND(SUM(total_funding_gap_4yr), 2) AS total_projected_4yr_gap,
    ROUND(AVG(total_funding_gap_4yr), 2) AS avg_projected_4yr_gap,
    ROUND(MAX(total_funding_gap_4yr), 2) AS max_projected_4yr_gap
FROM combined
GROUP BY dataset
ORDER BY total_projected_4yr_gap DESC;

-- Funding gap risk tier distribution.
WITH tiered AS (
    SELECT 'Grad/Professional' AS dataset, funding_gap_risk_tier, total_funding_gap_4yr
    FROM vw_gradprof_clean
    UNION ALL
    SELECT 'Parent PLUS' AS dataset, funding_gap_risk_tier, total_funding_gap_4yr
    FROM vw_parent_plus_clean
)
SELECT
    dataset,
    funding_gap_risk_tier,
    COUNT(*) AS student_count,
    ROUND(SUM(total_funding_gap_4yr), 2) AS total_gap,
    ROUND(AVG(total_funding_gap_4yr), 2) AS avg_gap
FROM tiered
GROUP BY dataset, funding_gap_risk_tier
ORDER BY dataset, total_gap DESC;


/*===============================================================================
  SECTION 5: STUDENT-LEVEL PRIORITIZATION
===============================================================================*/

-- Top 25 students with the largest projected 4-year funding gaps.
WITH combined AS (
    SELECT
        'Grad/Professional' AS dataset,
        student_id,
        total_funding_gap_4yr,
        funding_gap_risk_tier
    FROM vw_gradprof_clean
    UNION ALL
    SELECT
        'Parent PLUS' AS dataset,
        student_id,
        total_funding_gap_4yr,
        funding_gap_risk_tier
    FROM vw_parent_plus_clean
), ranked AS (
    SELECT
        dataset,
        student_id,
        ROUND(total_funding_gap_4yr, 2) AS total_funding_gap_4yr,
        funding_gap_risk_tier,
        RANK() OVER (ORDER BY total_funding_gap_4yr DESC) AS overall_gap_rank
    FROM combined
)
SELECT *
FROM ranked
WHERE overall_gap_rank <= 25
ORDER BY overall_gap_rank;

-- Students with a projected gap in every modeled year.
SELECT
    'Grad/Professional' AS dataset,
    student_id,
    ROUND(funding_gap_year_1, 2) AS year_1_gap,
    ROUND(funding_gap_year_2, 2) AS year_2_gap,
    ROUND(funding_gap_year_3, 2) AS year_3_gap,
    ROUND(funding_gap_year_4, 2) AS year_4_gap,
    ROUND(total_funding_gap_4yr, 2) AS total_funding_gap_4yr
FROM vw_gradprof_clean
WHERE funding_gap_year_1 > 0
  AND funding_gap_year_2 > 0
  AND funding_gap_year_3 > 0
  AND funding_gap_year_4 > 0
UNION ALL
SELECT
    'Parent PLUS' AS dataset,
    student_id,
    ROUND(funding_gap_year_1, 2),
    ROUND(funding_gap_year_2, 2),
    ROUND(funding_gap_year_3, 2),
    ROUND(funding_gap_year_4, 2),
    ROUND(total_funding_gap_4yr, 2)
FROM vw_parent_plus_clean
WHERE funding_gap_year_1 > 0
  AND funding_gap_year_2 > 0
  AND funding_gap_year_3 > 0
  AND funding_gap_year_4 > 0
ORDER BY total_funding_gap_4yr DESC;


/*===============================================================================
  SECTION 6: PROGRAM AND ENROLLMENT SEGMENT ANALYSIS
===============================================================================*/

-- Grad vs professional program comparison.
SELECT
    grad_or_professional_program,
    COUNT(*) AS student_count,
    ROUND(AVG(enrollment_intensity_rate), 3) AS avg_enrollment_intensity,
    ROUND(AVG(remaining_time_full_time_years), 2) AS avg_remaining_years,
    ROUND(SUM(total_funding_gap_4yr), 2) AS total_4yr_gap,
    ROUND(AVG(total_funding_gap_4yr), 2) AS avg_4yr_gap,
    SUM(CASE WHEN total_funding_gap_4yr > 0 THEN 1 ELSE 0 END) AS students_with_gap
FROM vw_gradprof_clean
GROUP BY grad_or_professional_program
ORDER BY total_4yr_gap DESC;

-- Enrollment intensity bands and projected funding exposure.
WITH enrollment_bands AS (
    SELECT
        'Grad/Professional' AS dataset,
        student_id,
        enrollment_intensity_rate,
        total_funding_gap_4yr
    FROM vw_gradprof_clean
    UNION ALL
    SELECT
        'Parent PLUS' AS dataset,
        student_id,
        enrollment_intensity_rate,
        total_funding_gap_4yr
    FROM vw_parent_plus_clean
)
SELECT
    dataset,
    CASE
        WHEN enrollment_intensity_rate >= 1.00 THEN 'Full-Time'
        WHEN enrollment_intensity_rate >= 0.75 THEN 'Three-Quarter Time'
        WHEN enrollment_intensity_rate >= 0.50 THEN 'Half-Time'
        WHEN enrollment_intensity_rate > 0 THEN 'Less Than Half-Time'
        ELSE 'Unknown'
    END AS enrollment_band,
    COUNT(*) AS student_count,
    ROUND(SUM(total_funding_gap_4yr), 2) AS total_4yr_gap,
    ROUND(AVG(total_funding_gap_4yr), 2) AS avg_4yr_gap
FROM enrollment_bands
GROUP BY dataset, enrollment_band
ORDER BY dataset, total_4yr_gap DESC;


/*===============================================================================
  SECTION 7: LIMITED EXCEPTION IMPACT ANALYSIS
===============================================================================*/

-- Analyze whether limited exception eligibility is associated with lower funding gaps.
SELECT
    'Grad/Professional' AS dataset,
    limited_exception_by_dates AS limited_exception_flag,
    COUNT(*) AS student_count,
    ROUND(SUM(total_funding_gap_4yr), 2) AS total_4yr_gap,
    ROUND(AVG(total_funding_gap_4yr), 2) AS avg_4yr_gap,
    ROUND(MAX(total_funding_gap_4yr), 2) AS max_4yr_gap
FROM vw_gradprof_clean
GROUP BY limited_exception_by_dates
UNION ALL
SELECT
    'Parent PLUS' AS dataset,
    limited_exception_flag,
    COUNT(*) AS student_count,
    ROUND(SUM(total_funding_gap_4yr), 2) AS total_4yr_gap,
    ROUND(AVG(total_funding_gap_4yr), 2) AS avg_4yr_gap,
    ROUND(MAX(total_funding_gap_4yr), 2) AS max_4yr_gap
FROM vw_parent_plus_clean
GROUP BY limited_exception_flag
ORDER BY dataset, avg_4yr_gap DESC;


/*===============================================================================
  SECTION 8: YEAR-OVER-YEAR GAP TRENDING
===============================================================================*/

-- Converts wide yearly gap fields into a long format for dashboards.
WITH yearly_gaps AS (
    SELECT 'Grad/Professional' AS dataset, student_id, '2026-27' AS award_year, funding_gap_year_1 AS funding_gap FROM vw_gradprof_clean
    UNION ALL SELECT 'Grad/Professional', student_id, '2027-28', funding_gap_year_2 FROM vw_gradprof_clean
    UNION ALL SELECT 'Grad/Professional', student_id, '2028-29', funding_gap_year_3 FROM vw_gradprof_clean
    UNION ALL SELECT 'Grad/Professional', student_id, '2029-30', funding_gap_year_4 FROM vw_gradprof_clean
    UNION ALL SELECT 'Parent PLUS', student_id, '2026-27', funding_gap_year_1 FROM vw_parent_plus_clean
    UNION ALL SELECT 'Parent PLUS', student_id, '2027-28', funding_gap_year_2 FROM vw_parent_plus_clean
    UNION ALL SELECT 'Parent PLUS', student_id, '2028-29', funding_gap_year_3 FROM vw_parent_plus_clean
    UNION ALL SELECT 'Parent PLUS', student_id, '2029-30', funding_gap_year_4 FROM vw_parent_plus_clean
)
SELECT
    dataset,
    award_year,
    COUNT(*) AS student_count,
    SUM(CASE WHEN funding_gap > 0 THEN 1 ELSE 0 END) AS students_with_gap,
    ROUND(SUM(funding_gap), 2) AS total_gap,
    ROUND(AVG(funding_gap), 2) AS avg_gap
FROM yearly_gaps
GROUP BY dataset, award_year
ORDER BY dataset, award_year;


/*===============================================================================
  SECTION 9: EXPORTABLE SUMMARY TABLES
  -------------------------------------------------------------------------------
  These CREATE TABLE AS statements save results that can be exported to CSV or used
  in Tableau, Power BI, or Excel dashboards.
===============================================================================*/

DROP TABLE IF EXISTS summary_student_gap_priority;
CREATE TABLE summary_student_gap_priority AS
WITH combined AS (
    SELECT
        'Grad/Professional' AS dataset,
        student_id,
        total_funding_gap_4yr,
        funding_gap_risk_tier
    FROM vw_gradprof_clean
    UNION ALL
    SELECT
        'Parent PLUS' AS dataset,
        student_id,
        total_funding_gap_4yr,
        funding_gap_risk_tier
    FROM vw_parent_plus_clean
)
SELECT
    dataset,
    student_id,
    ROUND(total_funding_gap_4yr, 2) AS total_funding_gap_4yr,
    funding_gap_risk_tier,
    CASE
        WHEN total_funding_gap_4yr >= 75000 THEN 'Immediate outreach recommended'
        WHEN total_funding_gap_4yr >= 50000 THEN 'High-priority review'
        WHEN total_funding_gap_4yr > 0 THEN 'Monitor and advise'
        ELSE 'No funding-gap action needed'
    END AS recommended_action
FROM combined
ORDER BY total_funding_gap_4yr DESC;

DROP TABLE IF EXISTS summary_dataset_kpis;
CREATE TABLE summary_dataset_kpis AS
WITH combined AS (
    SELECT 'Grad/Professional' AS dataset, student_id, total_funding_gap_4yr FROM vw_gradprof_clean
    UNION ALL
    SELECT 'Parent PLUS' AS dataset, student_id, total_funding_gap_4yr FROM vw_parent_plus_clean
)
SELECT
    dataset,
    COUNT(*) AS students_analyzed,
    SUM(CASE WHEN total_funding_gap_4yr > 0 THEN 1 ELSE 0 END) AS students_with_projected_gap,
    ROUND(100.0 * SUM(CASE WHEN total_funding_gap_4yr > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_with_projected_gap,
    ROUND(SUM(total_funding_gap_4yr), 2) AS total_projected_4yr_gap,
    ROUND(AVG(total_funding_gap_4yr), 2) AS avg_projected_4yr_gap
FROM combined
GROUP BY dataset;


/*===============================================================================
  SECTION 10: PORTFOLIO INTERPRETATION PROMPTS
  -------------------------------------------------------------------------------
  Use these outputs in your GitHub README or resume project description.
===============================================================================*/

-- README metric query: one-row overall project impact summary.
WITH combined AS (
    SELECT student_id, total_funding_gap_4yr FROM vw_gradprof_clean
    UNION ALL
    SELECT student_id, total_funding_gap_4yr FROM vw_parent_plus_clean
)
SELECT
    COUNT(*) AS total_student_records_analyzed,
    SUM(CASE WHEN total_funding_gap_4yr > 0 THEN 1 ELSE 0 END) AS students_with_projected_gap,
    ROUND(SUM(total_funding_gap_4yr), 2) AS total_projected_funding_gap,
    ROUND(AVG(total_funding_gap_4yr), 2) AS average_projected_gap_per_student
FROM combined;

/*
Suggested Resume Bullet:
- Built a SQL-based financial aid risk analysis project using 5,784 student loan
  records to clean, segment, and prioritize projected funding gaps across Graduate/
  Professional and Parent PLUS populations, creating KPI tables and student-level
  outreach prioritization outputs.

Suggested GitHub Project Title:
- Federal Student Loan Funding Gap Analysis with SQL

Suggested GitHub Description:
- An end-to-end SQL analytics project that transforms a NASFAA funding-gap workbook
  into clean analytical views, KPI summaries, student risk tiers, year-over-year
  funding gap trends, and exportable tables for dashboard reporting.
*/
