/*===============================================================================
 Project: MSU NASFAA Funding Gap Cleaning - SQL
 Author: Younuse Sabri
 Dataset: MSU_NASFAA_Funding_Gap_Model.xlsx

 Purpose:
   This SQL project converts a financial-aid funding gap workbook into a structured
   analytics workflow. It cleans raw student loan model data, standardizes numeric
   and percentage fields, creates reusable reporting views, and identifies students
   and program groups most affected by projected federal loan-limit changes.
===============================================================================*/


/*===============================================================================
  Section 1: raw table temps
  ----------------------------------------
  Use these CREATE, TABLE statements to create our dataset
===============================================================================*/

Drop Table if Exists raw_gradprof_loan_limits;
Create Table raw_gradprof_loan_limits (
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

Drop Table if Exists raw_parent_plus;
Create Table raw_parent_plus (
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
  Section 2: Data Quality Checks
===============================================================================*/

-- Count total rows and unique students in each raw table.
Select
    'Grad/Professional' as dataset,
    Count(*) as total_rows,
    Count(Distinct student_id) as unique_students,
    Count(*) - Count(Distinct student_id) as duplicate_student_rows
From raw_gradprof_loan_limits
Union all
Select
    'Parent PLUS' as dataset,
    Count(*) as total_rows,
    Count(Distinct student_id) as unique_students,
    Count(*) - Count(Distinct student_id) as duplicate_student_rows
From raw_parent_plus;

-- Identify missing or invalid student IDs.
Select 'Grad/Professional' as dataset, Count(*) as missing_or_invalid_student_ids
From raw_gradprof_loan_limits
Where student_id is NULL or TRIM(student_id) = '' or student_id not like 'M%'
Union all
Select 'Parent PLUS' as dataset, Count(*) as missing_or_invalid_student_ids
From raw_parent_plus
Where student_id is NULL or TRIM(student_id) = '' or student_id not like 'M%';


/*===============================================================================
  Section 3: Cleaning VIEWS
===============================================================================*/

Drop View if Exists vw_gradprof_clean;
Create View vw_gradprof_clean as
Select
    TRIM(student_id) as student_id,
    Cast(Replace(unsub_borrowed_2025_26, ',', '') as Real) as unsub_borrowed_2025_26,
    Cast(Replace(grad_plus_borrowed_2025_26, ',', '') as Real) as grad_plus_borrowed_2025_26,
    Cast(Replace(total_sub_unsub_gradprof_to_date, ',', '') as Real) as total_sub_unsub_gradprof_to_date,
    Cast(Replace(aggregate_sub_unsub_outstanding_balance, ',', '') as Real) as aggregate_sub_unsub_outstanding_balance,
    Cast(Replace(total_sub_unsub_gradplus_all_programs, ',', '') as Real) as total_sub_unsub_gradplus_all_programs,
    Cast(Replace(additional_heal_eligibility, ',', '') as Real) as additional_heal_eligibility,
    date(first_enrolled_date) as first_enrolled_date,
    date(first_direct_loan_disbursement_date) as first_direct_loan_disbursement_date,
    Cast(program_length_years as Real) as program_length_years,
    Cast(portion_completed_years as Real) as portion_completed_years,
    TRIM(grad_or_professional_program) as grad_or_professional_program,
    Cast(Replace(enrollment_intensity_pct, '%', '') as Real) / 100.0 as enrollment_intensity_rate,
    Cast(Replace(estimated_annual_coa_increase_pct, '%', '') as Real) as estimated_annual_coa_increase_rate,
    Cast(remaining_time_full_time_years as Real) as remaining_time_full_time_years,
    TRIM(limited_exception_by_dates) as limited_exception_by_dates,
    Cast(Replace(total_2025_26_unsub_gradplus, ',', '') as Real) as total_2025_26_unsub_gradplus,
    Cast(Replace(funding_gap_year_1, ',', '') as Real) as funding_gap_year_1,
    Cast(Replace(funding_gap_year_2, ',', '') as Real) as funding_gap_year_2,
    Cast(Replace(funding_gap_year_3, ',', '') as Real) as funding_gap_year_3,
    Cast(Replace(funding_gap_year_4, ',', '') as Real) as funding_gap_year_4,
    Cast(Replace(total_funding_gap_4yr, ',', '') as Real) as total_funding_gap_4yr,
    Case
        When Cast(Replace(total_funding_gap_4yr, ',', '') as Real) >= 75000 Then 'Critical Gap: $75K+'
        When Cast(Replace(total_funding_gap_4yr, ',', '') as Real) >= 50000 Then 'High Gap: $50K-$74,999'
        When Cast(Replace(total_funding_gap_4yr, ',', '') as Real) >= 25000 Then 'Moderate Gap: $25K-$49,999'
        When Cast(Replace(total_funding_gap_4yr, ',', '') as Real) > 0 Then 'Low Gap: Under $25K'
        Else 'No Projected Gap'
    End as funding_gap_risk_tier
From raw_gradprof_loan_limits;

Drop View if Exists vw_parent_plus_clean;
Create View vw_parent_plus_clean As
Select
    TRIM(student_id) as student_id,
    Cast(Replace(pplus_borrowed_2025_26, ',', '') as Real) as pplus_borrowed_2025_26,
    Cast(Replace(pplus_borrowed_to_date, ',', '') as Real) as pplus_borrowed_to_date,
    date(first_enrolled_date) as first_enrolled_date,
    date(first_direct_loan_disbursement_date) as first_direct_loan_disbursement_date,
    Cast(program_length_years as Real) as program_length_years,
    Cast(portion_completed_years as Real) as portion_completed_years,
    Cast(Replace(enrollment_intensity_pct, '%', '') as Real) / 100.0 as enrollment_intensity_rate,
    Cast(Replace(estimated_annual_coa_increase_pct, '%', '') as Real) as estimated_annual_coa_increase_rate,
    Cast(remaining_time_years as Real) as remaining_time_years,
    TRIM(limited_exception_flag) as limited_exception_flag,
    Cast(Replace(remaining_pplus_aggregate_after_2025_26, ',', '') as Real) as remaining_pplus_aggregate_after_2025_26,
    Cast(Replace(funding_gap_year_1, ',', '') as Real) as funding_gap_year_1,
    Cast(Replace(funding_gap_year_2, ',', '') as Real) as funding_gap_year_2,
    Cast(Replace(funding_gap_year_3, ',', '') as Real) as funding_gap_year_3,
    Cast(Replace(funding_gap_year_4, ',', '') as Real) as funding_gap_year_4,
    Cast(Replace(total_funding_gap_4yr, ',', '') as Real) as total_funding_gap_4yr,
    Case
        When Cast(Replace(total_funding_gap_4yr, ',', '') as Real) >= 75000 Then 'Critical Gap: $75K+'
        When Cast(Replace(total_funding_gap_4yr, ',', '') as Real) >= 50000 Then 'High Gap: $50K-$74,999'
        When Cast(Replace(total_funding_gap_4yr, ',', '') as Real) >= 25000 Then 'Moderate Gap: $25K-$49,999'
        When Cast(Replace(total_funding_gap_4yr, ',', '') as Real) > 0 Then 'Low Gap: Under $25K'
        Else 'No Projected Gap'
    End as funding_gap_risk_tier
From raw_parent_plus;


/*===============================================================================
  Section 4: Executive KPI Dashboard Queries
===============================================================================*/

-- Overall funding exposure across both loan populations.
With combined aS (
    Select 'Grad/Professional' as dataset, student_id, total_funding_gap_4yr
    From vw_gradprof_clean
    Union all
    Select 'Parent PLUS' as dataset, student_id, total_funding_gap_4yr
    From vw_parent_plus_clean
)
Select
    dataset,
    Count(*) as students_analyzed,
    Sum(Case When total_funding_gap_4yr > 0 Then 1 Else 0 End) as students_with_projected_gap,
    Round(100.0 * Sum(Case When total_funding_gap_4yr > 0 Then 1 Else 0 End) / Count(*), 2) as pct_with_projected_gap,
    Round(Sum(total_funding_gap_4yr), 2) as total_projected_4yr_gap,
    Round(AVG(total_funding_gap_4yr), 2) as avg_projected_4yr_gap,
    Round(MAX(total_funding_gap_4yr), 2) as max_projected_4yr_gap
From combined
Group by dataset
Order by total_projected_4yr_gap DESC;

-- Funding gap risk tier distribution.
With tiered as (
    Select 'Grad/Professional' as dataset, funding_gap_risk_tier, total_funding_gap_4yr
    From vw_gradprof_clean
    Union all
    Select 'Parent PLUS' as dataset, funding_gap_risk_tier, total_funding_gap_4yr
    From vw_parent_plus_clean
)
Select
    dataset,
    funding_gap_risk_tier,
    Count(*) as student_count,
    Round(Sum(total_funding_gap_4yr), 2) as total_gap,
    Round(AVG(total_funding_gap_4yr), 2) as avg_gap
From tiered
Group by dataset, funding_gap_risk_tier
Order by dataset, total_gap DESC;


/*===============================================================================
  Section 5: Student-Level Prioritization
===============================================================================*/

-- Top 25 students with the largest projected 4-year funding gaps.
With combined as (
    Select
        'Grad/Professional' as dataset,
        student_id,
        total_funding_gap_4yr,
        funding_gap_risk_tier
    From vw_gradprof_clean
    Union all
    Select
        'Parent PLUS' As dataset,
        student_id,
        total_funding_gap_4yr,
        funding_gap_risk_tier
    From vw_parent_plus_clean
), ranked as (
    Select
        dataset,
        student_id,
        Round(total_funding_gap_4yr, 2) as total_funding_gap_4yr,
        funding_gap_risk_tier,
        RANK() OVER (Order by total_funding_gap_4yr DESC) as overall_gap_rank
    From combined
)
Select *
From ranked
Where overall_gap_rank <= 25
Order by overall_gap_rank;

-- Students with a projected gap in every modeled year.
Select
    'Grad/Professional' as dataset,
    student_id,
    Round(funding_gap_year_1, 2) as year_1_gap,
    Round(funding_gap_year_2, 2) as year_2_gap,
    Round(funding_gap_year_3, 2) as year_3_gap,
    Round(funding_gap_year_4, 2) as year_4_gap,
    Round(total_funding_gap_4yr, 2) as total_funding_gap_4yr
From vw_gradprof_clean
Where funding_gap_year_1 > 0
  And funding_gap_year_2 > 0
  And funding_gap_year_3 > 0
  And funding_gap_year_4 > 0
Union all
Select
    'Parent PLUS' as dataset,
    student_id,
    Round(funding_gap_year_1, 2),
    Round(funding_gap_year_2, 2),
    Round(funding_gap_year_3, 2),
    Round(funding_gap_year_4, 2),
    Round(total_funding_gap_4yr, 2)
From vw_parent_plus_clean
Where funding_gap_year_1 > 0
  And funding_gap_year_2 > 0
  And funding_gap_year_3 > 0
  And funding_gap_year_4 > 0
Order by total_funding_gap_4yr DESC;


/*===============================================================================
  Section 6: Program And Enrollment Segment
===============================================================================*/

-- Grad vs professional program comparison.
Select
    grad_or_professional_program,
    Count(*) as student_count,
    Round(AVG(enrollment_intensity_rate), 3) as avg_enrollment_intensity,
    Round(AVG(remaining_time_full_time_years), 2) as avg_remaining_years,
    Round(Sum(total_funding_gap_4yr), 2) as total_4yr_gap,
    Round(AVG(total_funding_gap_4yr), 2) as avg_4yr_gap,
    Sum(Case When total_funding_gap_4yr > 0 Then 1 Else 0 End) as students_with_gap
From vw_gradprof_clean
Group by grad_or_professional_program
Order by total_4yr_gap DESC;

-- Enrollment intensity bands and projected funding exposure.
With enrollment_bands as (
    Select
        'Grad/Professional' as dataset,
        student_id,
        enrollment_intensity_rate,
        total_funding_gap_4yr
    From vw_gradprof_clean
    Union all
    Select
        'Parent PLUS' as dataset,
        student_id,
        enrollment_intensity_rate,
        total_funding_gap_4yr
    From vw_parent_plus_clean
)
Select
    dataset,
    Case
        When enrollment_intensity_rate >= 1.00 Then 'Full-Time'
        When enrollment_intensity_rate >= 0.75 Then 'Three-Quarter Time'
        When enrollment_intensity_rate >= 0.50 Then 'Half-Time'
        When enrollment_intensity_rate > 0 Then 'Less Than Half-Time'
        Else 'Unknown'
    End As enrollment_band,
    Count(*) as student_count,
    Round(Sum(total_funding_gap_4yr), 2) as total_4yr_gap,
    Round(AVG(total_funding_gap_4yr), 2) as avg_4yr_gap
From enrollment_bands
Group by dataset, enrollment_band
Order by dataset, total_4yr_gap DESC;


/*===============================================================================
  Section 7: Limited Exeception Impat
===============================================================================*/

-- Analyze whether limited exception eligibility is associated with lower funding gaps.
Select
    'Grad/Professional' as dataset,
    limited_exception_by_dates as limited_exception_flag,
    Count(*) as student_count,
    Round(Sum(total_funding_gap_4yr), 2) as total_4yr_gap,
    Round(AVG(total_funding_gap_4yr), 2) as avg_4yr_gap,
    Round(MAX(total_funding_gap_4yr), 2) as max_4yr_gap
From vw_gradprof_clean
Group by limited_exception_by_dates
Union all
Select
    'Parent PLUS' as dataset,
    limited_exception_flag,
    Count(*) as student_count,
    Round(Sum(total_funding_gap_4yr), 2) as total_4yr_gap,
    Round(AVG(total_funding_gap_4yr), 2) as avg_4yr_gap,
    Round(MAX(total_funding_gap_4yr), 2) as max_4yr_gap
From vw_parent_plus_clean
Group by limited_exception_flag
Order by dataset, avg_4yr_gap DESC;


/*===============================================================================
  Section 8: Year-over-Yea Gap Trend
===============================================================================*/

-- Converts wide yearly gap fields into a long format for dashboards.
With yearly_gaps as (
    Select 'Grad/Professional' as dataset, student_id, '2026-27' as award_year, funding_gap_year_1 as funding_gap From vw_gradprof_clean
    Union all Select 'Grad/Professional', student_id, '2027-28', funding_gap_year_2 From vw_gradprof_clean
    Union all Select 'Grad/Professional', student_id, '2028-29', funding_gap_year_3 From vw_gradprof_clean
    Union all Select 'Grad/Professional', student_id, '2029-30', funding_gap_year_4 From vw_gradprof_clean
    Union all Select 'Parent PLUS', student_id, '2026-27', funding_gap_year_1 From vw_parent_plus_clean
    Union all Select 'Parent PLUS', student_id, '2027-28', funding_gap_year_2 From vw_parent_plus_clean
    Union all Select 'Parent PLUS', student_id, '2028-29', funding_gap_year_3 From vw_parent_plus_clean
    Union all Select 'Parent PLUS', student_id, '2029-30', funding_gap_year_4 From vw_parent_plus_clean
)
Select
    dataset,
    award_year,
    Count(*) as student_count,
    Sum(Case When funding_gap > 0 Then 1 Else 0 End) as students_with_gap,
    Round(Sum(funding_gap), 2) as total_gap,
    Round(AVG(funding_gap), 2) as avg_gap
From yearly_gaps
Group by dataset, award_year
Order by dataset, award_year;


/*===============================================================================
  Section 9: Summary Tables
===============================================================================*/

Drop Table if Exists summary_student_gap_priority;
Create Table summary_student_gap_priority as
With combined as (
    Select
        'Grad/Professional' as dataset,
        student_id,
        total_funding_gap_4yr,
        funding_gap_risk_tier
    From vw_gradprof_clean
    Union all
    Select
        'Parent PLUS' as dataset,
        student_id,
        total_funding_gap_4yr,
        funding_gap_risk_tier
    From vw_parent_plus_clean
)
Select
    dataset,
    student_id,
    Round(total_funding_gap_4yr, 2) as total_funding_gap_4yr,
    funding_gap_risk_tier,
    Case
        When total_funding_gap_4yr >= 75000 Then 'Immediate outreach recommended'
        When total_funding_gap_4yr >= 50000 Then 'High-priority review'
        When total_funding_gap_4yr > 0 Then 'Monitor and advise'
        Else 'No funding-gap action needed'
    End as recommended_action
From combined
Order by total_funding_gap_4yr DESC;

Drop Table if Exists summary_dataset_kpis;
Create Table summary_dataset_kpis as
With combined as (
    Select 'Grad/Professional' as dataset, student_id, total_funding_gap_4yr From vw_gradprof_clean
    Union all
    Select 'Parent PLUS' as dataset, student_id, total_funding_gap_4yr From vw_parent_plus_clean
)
Select
    dataset,
    Count(*) as students_analyzed,
    Sum(Case When total_funding_gap_4yr > 0 Then 1 Else 0 End) as students_with_projected_gap,
    Round(100.0 * Sum(Case When total_funding_gap_4yr > 0 Then 1 Else 0 End) / Count(*), 2) as pct_with_projected_gap,
    Round(Sum(total_funding_gap_4yr), 2) as total_projected_4yr_gap,
    Round(AVG(total_funding_gap_4yr), 2) as avg_projected_4yr_gap
From combined
Group by dataset;


/*===============================================================================
  Section 10: Interpertation Analysis / Summary
===============================================================================*/

-- README metric query: one-row overall project impact summary.
With combined as (
    Select student_id, total_funding_gap_4yr From vw_gradprof_clean
    Union all
    Select student_id, total_funding_gap_4yr From vw_parent_plus_clean
)
Select
    Count(*) as total_student_records_analyzed,
    Sum(Case When total_funding_gap_4yr > 0 Then 1 Else 0 End) as students_with_projected_gap,
    Round(Sum(total_funding_gap_4yr), 2) as total_projected_funding_gap,
    Round(AVG(total_funding_gap_4yr), 2) as average_projected_gap_per_student
From combined;
