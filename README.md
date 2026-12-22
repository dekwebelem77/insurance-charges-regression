# Smoking, BMI & Insurance Charges: Linear Regression Analysis

Final project for STAT 214 (Statistics) at Hunter College, Fall 2026. Done in R with a 3-person team.

**Question:** Does BMI and whether you are a smoker or not affect medical cost charges?

## Data

[Medical Cost Personal Datasets](https://www.kaggle.com/datasets/mirichoi0218/insurance) on Kaggle (`insurance.csv`). 1,338 people, 7 columns:

| Column | What it is |
|---|---|
| age | age in years |
| sex | male / female |
| bmi | body mass index |
| children | number of children |
| smoker | yes / no |
| region | northeast, northwest, southeast, southwest |
| charges | medical charges billed by insurance ($), the response |

The data isn't included here. Download it from Kaggle and put `insurance.csv` next to `analysis.R`.

## What we did

1. **EDA:** summary stats, average charges by group, a correlation matrix, and correlations split by smoker and sex. Smoking had by far the biggest gap in average charges ($32,050 vs $8,434). The BMI vs charges scatterplot showed smokers' charges going up with BMI while non-smokers' stayed flat, which pointed to an interaction.
2. **Models:** compared a basic model (all variables) to one with a BMI × smoker interaction, then tested four more interactions (age × smoker, BMI × sex, age × children, region × smoker) with F tests and AIC.
3. **Checking the model:** residual plots, confidence intervals, and prediction intervals.

## EDA

Charges are right skewed: most people pay under $20,000, and a smaller group pays way more.

![Distribution of charges](figures/charges_histogram.png)

The main plot. Smokers pay more overall, and their charges climb with BMI (especially past 30), while non-smokers stay flat.

![BMI vs charges](figures/bmi_vs_charges.png)

![Age vs charges](figures/age_vs_charges.png)

![Children vs charges](figures/children_vs_charges.png)

| | BMI vs charges | Age vs charges |
|---|---|---|
| Everyone | 0.20 | 0.30 |
| Smokers | 0.81 | 0.37 |
| Non-smokers | 0.08 | 0.63 |
| Males | 0.23 | 0.28 |
| Females | 0.16 | 0.32 |

Correlation matrix:

| | age | bmi | children | charges |
|---|---|---|---|---|
| age | 1.00 | 0.11 | 0.04 | 0.30 |
| bmi | 0.11 | 1.00 | 0.01 | 0.20 |
| children | 0.04 | 0.01 | 1.00 | 0.07 |
| charges | 0.30 | 0.20 | 0.07 | 1.00 |

The BMI correlation jumps from 0.08 for non-smokers to 0.81 for smokers, which is the interaction.

## Results

| Model | Adj. R² | AIC | F test |
|---|---|---|---|
| Basic (no interaction) | 0.75 | 27115.5 | vs. final: F = 751.35, p < 2.2e-16 |
| **BMI × smoker (final)** | **0.84** | **26517.6** | |
| + age × smoker | 0.84 | 26519.6 | p = 0.92 |
| + BMI × sex | 0.84 | 26519.5 | p = 0.85 |
| + age × children | 0.84 | 26519.6 | p = 0.90 |
| + region × smoker | 0.84 | 26519.8 | p = 0.29 |

The BMI × smoker model had the lowest AIC, and none of the extra interactions helped.

- **Smoking:** for a 24-year-old woman in the northeast with a BMI of 31 and no kids, the model predicts about $29,153 if she smokes and $4,833 if she doesn't, a difference of about $24,320.
- **BMI:** for smokers, each extra BMI point adds about $1,340 to $1,546 more in charges than it does for non-smokers (95% CI). For non-smokers, BMI on its own wasn't significant (the interval crosses 0).

## Diagnostics

![Residuals vs fitted](figures/residuals_vs_fitted.png)

![Q-Q plot](figures/qq_plot.png)

![Residuals vs leverage](figures/residuals_vs_leverage.png)

No point crosses Cook's distance, so no single person is pulling the model around. But the residuals vs fitted plot has a pattern, and a group the model undercharges by $10,000 to $20,000.

## Limitations

- The residual plots show a pattern and the Q-Q plot bends away from the line, so the errors aren't normally spread out.
- The non-smoker prediction interval goes below $0, which can't happen with real bills.
- A log(charges) model could fix both, and BMI doesn't separate muscle from fat.

## Files

- `analysis.R`: all the code, from EDA to predictions. Running it saves every plot to `figures/`.
- `figures/`: the plots
