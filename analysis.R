library(tidyverse)
library(haven)
dir.create("data", showWarnings = FALSE)

cdc_url <- "https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/"
for (f in c("DEMO_J", "BMX_J", "PAQ_J")) {
  download.file(paste0(cdc_url, f, ".xpt"),
                destfile = file.path("data", paste0(f, ".xpt")),
                mode = "wb")
}

list.files("data")
demo <- read_xpt("data/DEMO_J.xpt")
bmx  <- read_xpt("data/BMX_J.xpt")
paq  <- read_xpt("data/PAQ_J.xpt")
dim(demo); dim(bmx); dim(paq)

# Selecting the appropriate columns
demo_small <- demo |> 
  select(SEQN, RIDAGEYR, RIAGENDR)
bmx_small  <- bmx  |> 
  select(SEQN, BMXBMI)
paq_small  <- paq  |> 
  select(SEQN, PAQ605, PAQ650)

# Combining to one table
Working_data <- demo_small |>
  inner_join(bmx_small, by = "SEQN") |>
  inner_join(paq_small, by = "SEQN")
head(Working_data)
View(Working_data)


# RECREATIONAL ACTIVITY (PAQ650) ------------------------------------------

# Rename, filter and create variables
Working_data1 <- Working_data |> 
  select(SEQN, RIDAGEYR, RIAGENDR, BMXBMI, PAQ650) |> 
  rename(ID_NUMBER = SEQN,
         AGE_IN_YEARS = RIDAGEYR,
         GENDER = RIAGENDR,
         BMI = BMXBMI,
         VIGOROUS_REC_ACTIVITY = PAQ650) |> 
  filter(AGE_IN_YEARS >= 20,
         !is.na(BMI),
         VIGOROUS_REC_ACTIVITY <= 2) |> 
  mutate(OBESE = if_else(BMI >= 30, 1, 0),
         VIGOROUS_REC = if_else(VIGOROUS_REC_ACTIVITY == 1, "YES", "NO"),
         SEX = if_else(GENDER == 1, "MALE", "FEMALE"))
dim(Working_data1)

#Summary table  
Working_data2 <- Working_data1 |> 
  group_by(VIGOROUS_REC, SEX) |> 
  summarise(MEAN_BMI = mean(BMI),
            obesity_pct = 100 * mean(OBESE),
            .groups = "drop")
head(Working_data2)
View(Working_data2)

# Logistic regression: vigorous recreational activity and obesity
model_rec <- glm(OBESE ~ VIGOROUS_REC + AGE_IN_YEARS + SEX,
                 data = Working_data1, family = binomial)
exp(cbind(OR = coef(model_rec), confint(model_rec)))

# Recreational activity model
nobs(model_rec)


# WORK ACTIVITY (PAQ605) --------------------------------------------------


# Rename, filter and create variables
Working_data_work1 <- Working_data |> 
  select(SEQN, RIDAGEYR, RIAGENDR, BMXBMI, PAQ605) |> 
  rename(ID_NUMBER = SEQN,
         AGE_IN_YEARS = RIDAGEYR,
         GENDER = RIAGENDR,
         BMI = BMXBMI,
         VIGOROUS_WORK_ACTIVITY = PAQ605) |> 
  filter(AGE_IN_YEARS >= 20,
         !is.na(BMI),
         VIGOROUS_WORK_ACTIVITY <= 2) |> 
  mutate(OBESE = if_else(BMI >= 30, 1, 0),
         VIGOROUS_WORK = if_else(VIGOROUS_WORK_ACTIVITY == 1, "YES", "NO"),
         SEX = if_else(GENDER == 1, "MALE", "FEMALE"))
dim(Working_data_work1)

#Summary table  
Working_data_work2 <- Working_data_work1 |> 
  group_by(VIGOROUS_WORK, SEX) |> 
  summarise(MEAN_BMI = mean(BMI),
            obesity_pct = 100 * mean(OBESE),
            .groups = "drop")
head(Working_data_work2)
View(Working_data_work2)

# Logistic regression: vigorous work activity and obesity
model_work <- glm(OBESE ~ VIGOROUS_WORK + AGE_IN_YEARS + SEX,
                  data = Working_data_work1, family = binomial)
exp(cbind(OR = coef(model_work), confint(model_work)))

# Work activity model
nobs(model_work)


# COMPARING THE TWO -------------------------------------------------------

# Extracting odds ratio
get_or <- function(m, label) {
  exp(cbind(OR = coef(m), confint(m))) |>
    as.data.frame() |>
    rownames_to_column("term") |>
    filter(str_detect(term, "VIGOROUS")) |>
    mutate(activity = label)
}

# Plotting data
plot_data <- bind_rows(get_or(model_work, "Vigorous work activity"),
                       get_or(model_rec,  "Vigorous recreational activity"))
names(plot_data)[3:4] <- c("low", "high")
ggplot(plot_data, aes(x = OR, 
                      y = activity)) +
  geom_vline(xintercept = 1, 
             linetype = "dashed") +
  geom_pointrange(aes(xmin = low, 
                      xmax = high)) +
  geom_text(aes(label = sprintf("OR %.2f (%.2f–%.2f)", OR, low, high)),
            vjust = -1.2, 
            size = 3.5) +
  scale_x_log10(limits = c(0.4, 2)) +
  labs(title = "Work versus recreational vigorous activity and odds of obesity",
       subtitle = "Work activity versus recreational activity",
       x = "Odds ratio (95% CI, log scale)", y = NULL,
       caption = "Source: NHANES 2017–2018. Unweighted logistic regression adjusted for age and sex.") +
  theme_minimal()

ggsave("figure1.png", width = 7, height = 3.5, dpi = 300)
