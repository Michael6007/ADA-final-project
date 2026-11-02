# ADA Final Project

**Project Title:** Workforce Staffing Capacity and Public Health Service Provision Among U.S. Local Health Departments: Analysis of the 2022 NACCHO National Profile

**Author:** Michael Appiah Frimpong  
**Institution:** Washington University in St. Louis, Brown School  
**Program:** Master of Public Health (MPH)  
**Concentration:** Epidemiology and Biostatistics  
**Year:** 2026

## 1. Project Overview

This project examines the association between workforce staffing capacity and the number of public health services directly provided by U.S. local health departments (LHDs).

## 2. Research Question

Among U.S. local health departments, is greater workforce staffing capacity associated with a higher number of public health services directly provided, after adjusting for population served, governance structure, and jurisdiction type?

## 3. Data Source

The analysis uses the 2022 NACCHO National Profile of Local Health Departments, ICPSR Study 39351.

Source: https://www.icpsr.umich.edu/web/HMCA/studies/39351

The original dataset included 942 responding departments. The final complete-case analytical sample included 900 departments.

## 4. Study Variables

**Exposure:** Total filled full-time equivalent (FTE) staffing, C5Q37.

**Outcome:** Number of public health services directly provided, calculated by summing 69 binary service indicators.

**Covariates:**
- Population served (C0POPCAT7)
- Governance structure (C0GOVCAT)
- Jurisdiction type (C0JURISDICTION)

## 5. Statistical Analysis

Analyses were conducted in R.

Descriptive statistics summarized staffing capacity, services provided, and organizational characteristics.

Spearman correlation assessed the unadjusted relationship between staffing and service provision.

Negative binomial regression estimated the adjusted association between natural log-transformed staffing and the number of services provided.

Model diagnostics included an assessment of Poisson overdispersion and a sensitivity analysis excluding potentially influential observations.

## 6. Key Findings

The final sample included 900 local health departments.

Mean staffing was 81.60 FTE, and the mean number of services directly provided was 31.41.

Spearman correlation showed a positive association between staffing and service provision (rho = 0.549, p < 0.001).

In the adjusted negative binomial regression, the staffing incidence rate ratio was 1.208 (95% CI: 1.178–1.240; p < 0.001).

The association remained similar in the sensitivity analysis.

These findings indicate an association between greater staffing capacity and more services directly provided. The cross-sectional study design does not establish causality.

## 7. Project Files

- `ADA_Final_Project_Michael_Frimpong.R` — reproducible analysis script
- `Table1_Continuous_Final.csv` — continuous descriptive statistics
- `Table1_Categorical_Final.csv` — categorical descriptive statistics
- `Table2_Negative_Binomial_Final.csv` — adjusted regression results
- `Model_Diagnostics_Final.csv` — model diagnostics and sensitivity analysis
- `Figure1_Staffing_Distribution_Final.png` — staffing distribution
- `Figure2_Staffing_vs_Services.png` — relationship between staffing and services

## 8. Reproducing the Analysis

1. Obtain the 2022 NACCHO National Profile public-use dataset from ICPSR Study 39351.
2. Load the original data in R and ensure the dataset object is named `da39351.0001`.
3. Save the dataset as `NACCHO_2022_Original.RData` in the same working directory as the analysis script.
4. Install the MASS package if necessary.
5. Run `ADA_Final_Project_Michael_Frimpong.R` from beginning to end.

The script generates the analytical dataset, descriptive statistics, regression estimates, figures, and model diagnostics.

## 9. Limitations

The analysis is cross-sectional and cannot establish causal relationships.

The outcome represents 69 selected directly provided service indicators rather than a comprehensive measure of Foundational Public Health Services capacity.

The regression uses complete cases and does not incorporate survey weights; findings should not be interpreted as nationally representative estimates.

## 10. Data Availability

The original public-use dataset is available from ICPSR Study 39351, subject to applicable data-use and redistribution terms.