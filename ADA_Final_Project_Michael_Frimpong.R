
# ============================================================
# WASHINGTON UNIVERSITY IN ST. LOUIS
# BROWN SCHOOL
# MASTER OF PUBLIC HEALTH (MPH)
# EPIDEMIOLOGY AND BIOSTATISTICS
# ============================================================
#
# ADVANCED DATA ANALYSIS (ADA) - FINAL PROJECT
#
# Project Title:
# Workforce Staffing Capacity and Public Health Service
# Provision Among U.S. Local Health Departments:
# Analysis of the 2022 NACCHO National Profile
#
# Author: Michael Appiah Frimpong
# Program: Master of Public Health (MPH)
# Concentration: Epidemiology and Biostatistics
# Institution: Washington University in St. Louis
# Academic Year: 2026
#
# Data Source:
# 2022 NACCHO National Profile of Local Health Departments
# ICPSR Study 39351
#
# Primary Analysis: Negative Binomial Regression
#
# ============================================================
# 1. LOAD THE ORIGINAL DATASET
# ============================================================

load("NACCHO_2022_Original.RData")

cat("Original sample size:", nrow(da39351.0001), "\n")


# ============================================================
# 2. IDENTIFY PUBLIC HEALTH SERVICE VARIABLES
# ============================================================

service_vars <- grep(
  "^C6Q.*A$",
  names(da39351.0001),
  value = TRUE
)

cat("Number of service indicators:", length(service_vars), "\n")


# ============================================================
# 3. PREPARE THE ANALYTICAL DATASET
# ============================================================

required_vars <- c(
  "C5Q37",
  "C0POPCAT7",
  "C0GOVCAT",
  "C0JURISDICTION",
  service_vars
)

analysis_data <- da39351.0001[
  complete.cases(da39351.0001[, required_vars]),
]

cat("Final analytical sample:", nrow(analysis_data), "\n")


# ============================================================
# 4. CREATE THE SERVICE COUNT OUTCOME
# ============================================================

service_binary <- sapply(service_vars, function(v) {
  as.integer(
    as.character(analysis_data[[v]]) == "(1) checked"
  )
})

analysis_data$service_count <- rowSums(service_binary)

summary(analysis_data$service_count)


# ============================================================
# 5. DESCRIPTIVE STATISTICS
# ============================================================

summary(analysis_data$C5Q37)
sd(analysis_data$C5Q37)

summary(analysis_data$service_count)
sd(analysis_data$service_count)

table(analysis_data$C0POPCAT7)
table(analysis_data$C0GOVCAT)
table(analysis_data$C0JURISDICTION)


# ============================================================
# 6. SPEARMAN CORRELATION
# ============================================================

spearman_result <- cor.test(
  analysis_data$C5Q37,
  analysis_data$service_count,
  method = "spearman",
  exact = FALSE
)

print(spearman_result)


# ============================================================
# 7. NEGATIVE BINOMIAL REGRESSION
# ============================================================

library(MASS)

model_log <- glm.nb(
  service_count ~ log(C5Q37) +
    C0POPCAT7 +
    C0GOVCAT +
    C0JURISDICTION,
  data = analysis_data
)

summary(model_log)


# ============================================================
# 8. INCIDENCE RATE RATIOS AND 95% CONFIDENCE INTERVALS
# ============================================================

coefficients <- coef(model_log)
standard_errors <- sqrt(diag(vcov(model_log)))

results <- data.frame(
  Variable = names(coefficients),
  IRR = exp(coefficients),
  Lower_95_CI = exp(coefficients - 1.96 * standard_errors),
  Upper_95_CI = exp(coefficients + 1.96 * standard_errors),
  P_value = summary(model_log)$coefficients[, 4],
  row.names = NULL
)

print(results)

write.csv(
  results,
  "Table2_Negative_Binomial_Final.csv",
  row.names = FALSE
)


# ============================================================
# 9. FIGURE 1: WORKFORCE STAFFING DISTRIBUTION
# ============================================================

png(
  "Figure1_Staffing_Distribution_Final.png",
  width = 1800,
  height = 1200,
  res = 200
)

hist(
  log(analysis_data$C5Q37),
  breaks = 30,
  col = "steelblue",
  border = "white",
  main = "Distribution of LHD Workforce Staffing",
  xlab = "Natural log of total filled FTE",
  ylab = "Number of local health departments"
)

dev.off()


# ============================================================
# 10. FIGURE 2: STAFFING AND PUBLIC HEALTH SERVICES
# ============================================================

png(
  "Figure1_Staffing_Distribution_Final.png",
  width = 1800,
  height = 1200,
  res = 200
)

plot(
  analysis_data$C5Q37,
  analysis_data$service_count,
  log = "x",
  pch = 19,
  col = rgb(0.1, 0.3, 0.7, 0.35),
  main = "Workforce Staffing and Public Health Services",
  xlab = "Total filled FTE (logarithmic scale)",
  ylab = "Number of services directly provided"
)

dev.off()


# ============================================================
# 11. TABLE 1: DESCRIPTIVE STATISTICS
# ============================================================

# Continuous variables
table1_continuous <- data.frame(
  Variable = c(
    "Total filled FTE",
    "Number of services directly provided"
  ),
  N = c(
    sum(!is.na(analysis_data$C5Q37)),
    sum(!is.na(analysis_data$service_count))
  ),
  Mean = c(
    mean(analysis_data$C5Q37),
    mean(analysis_data$service_count)
  ),
  SD = c(
    sd(analysis_data$C5Q37),
    sd(analysis_data$service_count)
  ),
  Median = c(
    median(analysis_data$C5Q37),
    median(analysis_data$service_count)
  ),
  Minimum = c(
    min(analysis_data$C5Q37),
    min(analysis_data$service_count)
  ),
  Maximum = c(
    max(analysis_data$C5Q37),
    max(analysis_data$service_count)
  )
)

# Categorical variables
make_frequency_table <- function(variable, label) {
  counts <- table(variable)
  
  data.frame(
    Variable = label,
    Category = names(counts),
    Frequency = as.integer(counts),
    Percentage = round(
      100 * as.numeric(counts) / sum(counts), 1
    )
  )
}

table1_categorical <- rbind(
  make_frequency_table(
    analysis_data$C0POPCAT7,
    "Population served"
  ),
  make_frequency_table(
    analysis_data$C0GOVCAT,
    "Governance structure"
  ),
  make_frequency_table(
    analysis_data$C0JURISDICTION,
    "Jurisdiction type"
  )
)

# Display tables
print(table1_continuous)
print(table1_categorical)

# Save tables
write.csv(
  table1_continuous,
  "Table1_Continuous_Final.csv",
  row.names = FALSE
)

write.csv(
  table1_categorical,
  "Table1_Categorical_Final.csv",
  row.names = FALSE
)

# ============================================================
# 12. MODEL DIAGNOSTICS AND SENSITIVITY ANALYSIS
# ============================================================

# Fit Poisson regression for comparison
model_poisson <- glm(
  service_count ~ log(C5Q37) +
    C0POPCAT7 + C0GOVCAT + C0JURISDICTION,
  family = poisson(link = "log"),
  data = analysis_data
)

# Check Poisson overdispersion
poisson_dispersion <- sum(
  residuals(model_poisson, type = "pearson")^2
) / df.residual(model_poisson)

cat("Poisson dispersion:", poisson_dispersion, "\n")

# Check negative binomial dispersion
nb_dispersion <- sum(
  residuals(model_log, type = "pearson")^2
) / df.residual(model_log)

cat("Negative binomial dispersion:", nb_dispersion, "\n")

# Identify potentially influential observations
cooks_d <- cooks.distance(model_log)
influence_cutoff <- 4 / nrow(analysis_data)

cat(
  "Observations above Cook's D cutoff:",
  sum(cooks_d > influence_cutoff),
  "\n"
)

# Refit after excluding flagged observations
model_sensitivity <- MASS::glm.nb(
  service_count ~ log(C5Q37) +
    C0POPCAT7 + C0GOVCAT + C0JURISDICTION,
  data = analysis_data[cooks_d <= influence_cutoff, ]
)

# Compare staffing IRRs
primary_irr <- exp(coef(model_log)["log(C5Q37)"])
sensitivity_irr <- exp(coef(model_sensitivity)["log(C5Q37)"])

cat("Primary staffing IRR:", primary_irr, "\n")
cat("Sensitivity staffing IRR:", sensitivity_irr, "\n")

# Save diagnostics
diagnostics <- data.frame(
  Measure = c(
    "Poisson dispersion",
    "Negative binomial dispersion",
    "Influential observations",
    "Primary staffing IRR",
    "Sensitivity staffing IRR"
  ),
  Value = c(
    poisson_dispersion,
    nb_dispersion,
    sum(cooks_d > influence_cutoff),
    primary_irr,
    sensitivity_irr
  )
)

write.csv(
  diagnostics,
  "Model_Diagnostics_Final.csv",
  row.names = FALSE
)

print(diagnostics)


# ============================================================
# END OF ADA FINAL PROJECT SCRIPT
# Michael Appiah Frimpong
# Washington University in St. Louis
# ============================================================
