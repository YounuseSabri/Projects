#   Business Analytics Portfolio

Hi, I’m Younuse Sabri. I am a student at Montclair State University studying **Business Analytics major** and passionate about turning data into business decisions through **SQL, Python, and Machine Learning**.  
This portfolio showcases projects in customer analytics, healthcare risk analysis, and predictive modeling.

---

##  Portfolio Summary

| Project | Focus Area | Tools | Key Deliverables |
|---|---|---|---|
| **Loan Data Cleaning & Reporting (SQL)** | Banking analytics, segmentation, sell strategies | SQL | KPI dashboard queries, customer segmentation, conversion analysis, executive summary |
| **Loan Classification Analysis** | Predicting personal loan acceptance | Python, scikit-learn, ANN, kNN, Gen AI | Model comparison, classification metrics, ROC AUC evaluation |
| **NASFAA 5-Year Financial Forecast Cleaning (SQL)** | Higher-ed aid forecasting under federal policy changes | SQL | Standardized loan-limit views, funding-gap fields), and policy-impact-ready forecasting dataset |
| **Diabetes Exploration Analysis** | Healthcare classification modeling | Python, scikit-learn | EDA, missing-value treatment, logistic regression evaluation |

---

##  1) Loan Data Cleaning & Reporting (SQL)

**Goal:** Analyze "Universal Bank" customer behavior to identify high-value segments, personal loan trends, and cross-sell opportunities.

### Highlights
- Performed data quality and duplicate checks.
- Built KPI-style summaries (customer counts, conversion rates, product usage).
- Created segmentation by education, income, and age group.
- Designed cross-sell prioritization logic for non-loan customers.
- Generated an executive summary query for business reporting.

---

##  2) Loan Classification Analysis (ML)

**Goal:** Predict whether customers will accept a personal loan offer and compare model effectiveness.

### Model Performance Summary

| Model | Accuracy | Class 1 Precision | Class 1 Recall | Class 1 F1 | ROC AUC |
|---|---:|---:|---:|---:|---:|
| ANN | 0.92 | 0.69 | 0.44 | 0.53 | 0.914 |
| Logistic Regression | 0.94 | 0.86 | 0.50 | 0.63 | 0.950 |
| KNN | 0.91 | 0.77 | 0.11 | 0.20 | 0.785 |
| Decision Tree | 0.98 | 0.92 | 0.89 | 0.90 | 0.939 |
| Random Forest | 0.97 | 1.00 | 0.72 | 0.84 | 0.990 |

### Key Takeaways
- Decision Tree delivered the strongest balance on Class 1 metrics.
- Random Forest achieved the highest ROC AUC and perfect Class 1 precision.
- Logistic Regression provided a strong interpretable baseline.
- Created Gemini API Key to generate ai text to review models of any current/future bank loan datsets

---

##  3) NASFAA Data Cleaning (SQL)

**Goal:** Build a clean, analysis-ready SQL layer with NASFAA-style financial aid forecasting that estimates how proposed federal policy changes ("Big Beautiful Bill") could affect student borrowing capacity and funding gaps over a multi-year horizon using synthetic data of Montclair State University Students.

### Highlights
- Created raw staging tables for graduate/professional loan-limit data and Parent PLUS data to preserve source structure before transformation.
- Performed quality checks for row counts, duplicate student IDs, and invalid/missing ID patterns (expected `M%` format).
- Built cleaned SQL views (`vw_gradprof_clean`, `vw_parent_plus_clean`) with standardized data types for money fields, percentages, dates, and program progression variables.
- Converted annual and cumulative borrowing fields into numeric-ready metrics for forecasting, including unsubsidized, Grad PLUS, and Parent PLUS amounts.
- Prepared multi-year gap variables (`funding_gap_year_1` to `funding_gap_year_4`, total funding gap) to support 5-year scenario planning and policy impact for student gap affordability.

---

##  Skills Demonstrated

- **SQL Analytics:** Data cleaning, segmentation, ranking, KPI reporting
- **Machine Learning:** Classification, feature preparation, model comparison
- **Business Framing:** Conversion analysis, customer targeting, executive summaries
- **Data Storytelling:** Translating metrics into actionable recommendations

---

##  4) Diabetes Exploration Analysis (ML)

**Goal:** Explore and model diabetes outcome prediction from clinical data.

### Highlights
- Conducted target distribution review and feature correlation analysis.
- Addressed data quality concerns before modeling.
- Trained and evaluated classification models (including logistic regression).

---

##  Skills Demonstrated

- **SQL Analytics:** Data cleaning, segmentation, ranking, KPI reporting
- **Machine Learning:** Classification, feature preparation, model comparison
- **Business Framing:** Conversion analysis, customer targeting, executive summaries
- **Data Storytelling:** Translating metrics into actionable recommendations
---

##  Author

**Younuse Sabri**  
Business Analytics Major  
- LinkedIn: [https://Linkedin.com/in/Younuse-Sabri/]
- GitHub: [https://Github.com/YounuseSabri/)]
- Email: [Younuse.Sabri@outlook.com]
