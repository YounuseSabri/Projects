/* Section 1: Creating Raw Tables */

Drop Table if Exists raw_gradprof_loan_limits;

Create Table raw_gradprof_loan_limits (
    student_id Text,
    unsub_borrowed_2025_26 Text,
    grad_plus_borrowed_2025_26 Text,
    total_sub_unsub_gradprof_to_date Text,
    aggregate_sub_unsub_outstanding_balance Text,
    total_sub_unsub_gradplus_all_programs Text,
    additional_heal_eligibility Text,
    first_enrolled_date Text,
    first_direct_loan_disbursement_date Text,
    program_length_years Text,
    portion_completed_years Text,
    grad_or_professional_program Text,
    enrollment_intensity_pct Text,
    estimated_annual_coa_increase_pct Text,
    remaining_time_full_time_years Text,
    limited_exception_by_dates Text,
    total_2025_26_unsub_gradplus Text,
    funding_gap_year_1 Text,
    funding_gap_year_2 Text,
    funding_gap_year_3 Text,
    funding_gap_year_4 Text,
    total_funding_gap_4yr Text
);


Drop Table if Exists raw_parent_plus;

Create Table raw_parent_plus (
    student_id Text,
    pplus_borrowed_2025_26 Text,
    pplus_borrowed_to_date Text,
    first_enrolled_date Text,
    first_direct_loan_disbursement_date Text,
    program_length_years Text,
    portion_completed_years Text,
    enrollment_intensity_pct Text,
    estimated_annual_coa_increase_pct Text,
    remaining_time_years Text,
    limited_exception_flag Text,
    remaining_pplus_aggregate_after_2025_26 Text,
    funding_gap_year_1 Text,
    funding_gap_year_2 Text,
    funding_gap_year_3 Text,
    funding_gap_year_4 Text,
    total_funding_gap_4yr Text
);


/* Section 2: Basic Data Checks */

Select
    'Grad/Professional' as dataset,
    Count(*) as total_rows,
    Count(Distinct student_id) as unique_students,
    Count(*) - Count(Distinct student_id) as duplicate_student_rows
From raw_gradprof_loan_limits;

Select
    'Parent PLUS' as dataset,
    Count(*) as total_rows,
    Count(Distinct student_id) as unique_students,
    Count(*) - Count(Distinct student_id) as duplicate_student_rows
From raw_parent_plus;


Select
    student_id
From raw_gradprof_loan_limits
Where student_id is NULL
   or Trim(student_id) = ''
   or student_id not like 'M%';


Select
    student_id
From raw_parent_plus
Where student_id is NULL
   or Trim(student_id) = ''
   or student_id not like 'M%';


/* Section 3: Clean Grad/Professional Table */

Drop View if Exists vw_gradprof_clean;

Create View vw_gradprof_clean as
Select
    Trim(student_id) as student_id,

    Cast(Replace(unsub_borrowed_2025_26, ',', '') as Real) as unsub_borrowed_2025_26,
    Cast(Replace(grad_plus_borrowed_2025_26, ',', '') as Real) as grad_plus_borrowed_2025_26,
    Cast(Replace(total_sub_unsub_gradprof_to_date, ',', '') as Real) as total_sub_unsub_gradprof_to_date,
    Cast(Replace(aggregate_sub_unsub_outstanding_balance, ',', '') as Real) as aggregate_sub_unsub_outstanding_balance,
    Cast(Replace(total_sub_unsub_gradplus_all_programs, ',', '') as Real) as total_sub_unsub_gradplus_all_programs,
    Cast(Replace(additional_heal_eligibility, ',', '') as Real) as additional_heal_eligibility,

    Date(first_enrolled_date) as first_enrolled_date,
    Date(first_direct_loan_disbursement_date) as first_direct_loan_disbursement_date,

    Cast(program_length_years as Real) as program_length_years,
    Cast(portion_completed_years as Real) as portion_completed_years,

    Trim(grad_or_professional_program) as grad_or_professional_program,

    Cast(Replace(enrollment_intensity_pct, '%', '') as Real) / 100.0 as enrollment_intensity_rate,
    Cast(Replace(estimated_annual_coa_increase_pct, '%', '') as Real) / 100.0 as estimated_annual_coa_increase_rate,

    Cast(remaining_time_full_time_years as Real) as remaining_time_full_time_years,

    Trim(limited_exception_by_dates) as limited_exception_by_dates,

    Cast(Replace(total_2025_26_unsub_gradplus, ',', '') as Real) as total_2025_26_unsub_gradplus,
    Cast(Replace(funding_gap_year_1, ',', '') as Real) as funding_gap_year_1,
    Cast(Replace(funding_gap_year_2, ',', '') as Real) as funding_gap_year_2,
    Cast(Replace(funding_gap_year_3, ',', '') as Real) as funding_gap_year_3,
    Cast(Replace(funding_gap_year_4, ',', '') as Real) as funding_gap_year_4,
    Cast(Replace(total_funding_gap_4yr, ',', '') as Real) as total_funding_gap_4yr

From raw_gradprof_loan_limits;


/* Section 4: Clean Parent PLUS Table */

Drop View if Exists vw_parent_plus_clean;

Create View vw_parent_plus_clean as
Select
    Trim(student_id) as student_id,

    Cast(Replace(pplus_borrowed_2025_26, ',', '') as Real) as pplus_borrowed_2025_26,
    Cast(Replace(pplus_borrowed_to_date, ',', '') as Real) as pplus_borrowed_to_date,

    Date(first_enrolled_date) as first_enrolled_date,
    Date(first_direct_loan_disbursement_date) as first_direct_loan_disbursement_date,

    Cast(program_length_years as Real) as program_length_years,
    Cast(portion_completed_years as Real) as portion_completed_years,

    Cast(Replace(enrollment_intensity_pct, '%', '') as Real) / 100.0 as enrollment_intensity_rate,
    Cast(Replace(estimated_annual_coa_increase_pct, '%', '') as Real) / 100.0 as estimated_annual_coa_increase_rate,

    Cast(remaining_time_years as Real) as remaining_time_years,

    Trim(limited_exception_flag) as limited_exception_flag,

    Cast(Replace(remaining_pplus_aggregate_after_2025_26, ',', '') as Real) as remaining_pplus_aggregate_after_2025_26,
    Cast(Replace(funding_gap_year_1, ',', '') as Real) as funding_gap_year_1,
    Cast(Replace(funding_gap_year_2, ',', '') as Real) as funding_gap_year_2,
    Cast(Replace(funding_gap_year_3, ',', '') as Real) as funding_gap_year_3,
    Cast(Replace(funding_gap_year_4, ',', '') as Real) as funding_gap_year_4,
    Cast(Replace(total_funding_gap_4yr, ',', '') as Real) as total_funding_gap_4yr

From raw_parent_plus;


/* Section 5: Check Cleaned Data */

Select *
From vw_gradprof_clean
Limit 10;


Select *
From vw_parent_plus_clean
Limit 10;


Select
    Count(*) as gradprof_clean_rows
From vw_gradprof_clean;


Select
    Count(*) as parent_plus_clean_rows
From vw_parent_plus_clean;
