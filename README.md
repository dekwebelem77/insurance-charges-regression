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

## Results

| Model | Adj. R² | F test vs. interaction model |
|---|---|---|
| Basic (no interaction) | 0.75 | F = 751.35, p < 2.2e-16 |
| **BMI × smoker (final)** | **0.84** | |
| + age × smoker | 0.84 | p = 0.92 |
| + BMI × sex | 0.84 | p = 0.85 |
| + age × children | 0.84 | p = 0.90 |
| + region × smoker | 0.84 | p = 0.29 |

The BMI × smoker model also had the lowest AIC.

- **Smoking:** for a 24-year-old woman in the northeast with a BMI of 31 and no kids, the model predicts about $29,153 if she smokes and $4,833 if she doesn't, a difference of about $24,320.
- **BMI:** for smokers, each extra BMI point adds about $1,340 to $1,546 more in charges than it does for non-smokers (95% CI). For non-smokers, BMI on its own wasn't significant (the interval crosses 0).

## Limitations

- The residual plots show a pattern and the Q-Q plot bends away from the line, so the errors aren't normally spread out.
- The non-smoker prediction interval goes below $0, which can't happen with real bills.
- A log(charges) model could fix both, and BMI doesn't separate muscle from fat.

## Files

- `analysis.R`: all the code, from EDA to predictions
