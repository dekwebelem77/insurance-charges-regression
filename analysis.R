# STAT 214 Final Project - Hunter College, Fall 2026
# Does BMI and whether you are a smoker or not affect medical cost charges?

library(dplyr)
library(ggplot2)

dir.create("figures", showWarnings = FALSE)

# Data: Medical Cost Personal Datasets (Kaggle). Put insurance.csv in the same folder.
DARF <- read.csv("insurance.csv")


# Facts about the data ----
nrow(DARF)
ncol(DARF)
names(DARF)
summary(DARF)

DARF %>% summarise(mean(charges), median(charges), max(charges), min(charges))


# Average charges by group ----
DARF %>% group_by(smoker) %>% summarise(mean(charges))   # biggest gap
DARF %>% group_by(sex) %>% summarise(mean(charges))
DARF %>% group_by(region) %>% summarise(mean(charges))
DARF %>% group_by(children) %>% summarise(mean(charges))

# Does children interact with smoker?
DARF %>% group_by(smoker, children) %>% summarise(mean(charges))
# the smoker gap stays about the same across number of kids, so no interaction


# Plots ----

# How charges are spread out (right skewed)
spread_chart <- ggplot(DARF, aes(charges)) +
  geom_histogram(bins = 30) +
  labs(title = "Distribution of Charges", x = "Charges ($)", y = "Count")
spread_chart
ggsave("figures/charges_histogram.png", spread_chart, width = 7, height = 4.5)

# BMI vs charges, colored by smoker (the main plot)
bmi_plot <- ggplot(DARF, aes(bmi, charges, colour = smoker)) +
  geom_point() +
  labs(title = "BMI vs Charges", x = "BMI", y = "Charges ($)", colour = "Smoker")
bmi_plot
ggsave("figures/bmi_vs_charges.png", bmi_plot, width = 7, height = 4.5)
# smokers' charges climb with BMI, non-smokers' stay flat -> interaction

# Age vs charges, colored by smoker
age_plot <- ggplot(DARF, aes(age, charges, colour = smoker)) +
  geom_point() +
  labs(title = "Age vs Charges", x = "Age", y = "Charges ($)", colour = "Smoker")
age_plot
ggsave("figures/age_vs_charges.png", age_plot, width = 7, height = 4.5)

# Children vs charges
child_plot <- ggplot(DARF, aes(factor(children), charges, colour = smoker)) +
  geom_boxplot() +
  labs(title = "Number of Children vs Charges", x = "Number of Children", y = "Charges ($)", colour = "Smoker")
child_plot
ggsave("figures/children_vs_charges.png", child_plot, width = 7, height = 4.5)

# BMI by sex
sex_bmi_plot <- ggplot(DARF, aes(x = sex, y = bmi, colour = smoker)) +
  geom_boxplot() +
  labs(title = "BMI by Sex", x = "Sex", y = "BMI", colour = "Smoker")
sex_bmi_plot
ggsave("figures/bmi_by_sex.png", sex_bmi_plot, width = 6, height = 4.5)

# Smoking rate by sex
smoker_sex_plot <- ggplot(DARF, aes(x = sex, fill = smoker)) +
  geom_bar(position = "fill") +
  labs(title = "Smokers by Sex", x = "Sex", y = "Proportion", fill = "Smoker")
smoker_sex_plot
ggsave("figures/smokers_by_sex.png", smoker_sex_plot, width = 6, height = 4.5)


# Correlations ----

# Correlation matrix of the number columns
col_numbers <- select(DARF, age, bmi, children, charges)
cor(col_numbers)
# age has the strongest link to charges (0.30), children the weakest (0.07)

# Split into groups (smoking is categorical, so we split instead of correlating it)
real_smokers <- DARF %>% filter(smoker == "yes")
non_smokers  <- DARF %>% filter(smoker == "no")
males        <- DARF %>% filter(sex == "male")
femmales     <- DARF %>% filter(sex == "female")

# BMI vs charges
cor(real_smokers$bmi, real_smokers$charges)   # 0.81
cor(non_smokers$bmi, non_smokers$charges)     # 0.08
cor(males$bmi, males$charges)                 # 0.23
cor(femmales$bmi, femmales$charges)           # 0.16

# Age vs charges
cor(real_smokers$age, real_smokers$charges)   # 0.37
cor(non_smokers$age, non_smokers$charges)     # 0.63
cor(males$age, males$charges)                 # 0.28
cor(femmales$age, femmales$charges)           # 0.32


# Models ----

# Basic model: everything, no interaction
basic_model <- lm(charges ~ age + sex + bmi + children + region + smoker, data = DARF)
summary(basic_model)     # adj R^2 = 0.75
anova(basic_model)       # adding each variable one at a time

# Interaction model: BMI x smoker (final model)
interaction_mdel <- lm(charges ~ age + sex + bmi + children + region + smoker + bmi * smoker, data = DARF)
summary(interaction_mdel)   # adj R^2 = 0.84
anova(basic_model, interaction_mdel)   # F = 751.35, p < 2.2e-16 -> keep the interaction
step(interaction_mdel)                 # nothing removed

# Other interactions we tested (none of them helped)
thd_mdel   <- lm(charges ~ age + sex + bmi + children + region + smoker + bmi * smoker + age * smoker, data = DARF)
frth_model <- lm(charges ~ age + sex + bmi + children + region + smoker + bmi * smoker + bmi * sex, data = DARF)
ffth_model <- lm(charges ~ age + sex + bmi + children + region + smoker + bmi * smoker + age * children, data = DARF)
sxth_model <- lm(charges ~ age + sex + bmi + children + region + smoker + bmi * smoker + region * smoker, data = DARF)

anova(interaction_mdel, thd_mdel)     # age x smoker:    p = 0.92
anova(interaction_mdel, frth_model)   # BMI x sex:       p = 0.85
anova(interaction_mdel, ffth_model)   # age x children:  p = 0.90
anova(interaction_mdel, sxth_model)   # region x smoker: p = 0.29

AIC(basic_model, interaction_mdel, thd_mdel, frth_model, ffth_model, sxth_model)


# Checking the final model ----
plot(interaction_mdel)

# save the diagnostic plots
png("figures/residuals_vs_fitted.png", width = 900, height = 600)
plot(interaction_mdel, which = 1)
dev.off()
png("figures/qq_plot.png", width = 900, height = 600)
plot(interaction_mdel, which = 2)
dev.off()
png("figures/residuals_vs_leverage.png", width = 900, height = 600)
plot(interaction_mdel, which = 5)
dev.off()
confint(interaction_mdel)   # bmi:smokeryes = (1340, 1546)


# Prediction intervals ----
# Heidi: 24, female, BMI 31, no kids, northeast. Same person, smoker vs non-smoker.
heidi <- data.frame(age = 24, sex = "female", bmi = 31, children = 0,
                    region = "northeast", smoker = "yes")
heidi_not <- data.frame(age = 24, sex = "female", bmi = 31, children = 0,
                        region = "northeast", smoker = "no")

predict(interaction_mdel, newdata = heidi, interval = "prediction")      # 29,153 (19,605 to 38,701)
predict(interaction_mdel, newdata = heidi_not, interval = "prediction")  # 4,833 (lower end below 0)
