# NHANES_mini_analysis
Self-directed R analysis of NHANES 2017-2018: vigorous work and recreational activity and obesity in adults 20 years and over.

## Question
Is vigorous physical activity associated with obesity in adults, and does it matter whether the activity is done at work or as a recreational activity?

## Data
NHANES 2017–2018 (CDC): demographics (DEMO_J), body measures (BMX_J) and physical activity (PAQ_J). Run `analysis.R` to download the files into a `data` folder.

## Methods
I merged the files by participant ID and kept adults aged 20 and over with a valid BMI and a yes or no answer on vigorous activity. Obesity was defined as BMI ≥ 30. I ran two logistic regression models, each adjusted for age and sex:

1. Vigorous work activity (PAQ605): 5,169 adults
2. Vigorous recreational activity (PAQ650): 5,175 adults

## Findings
In this unweighted analysis, adults who reported vigorous work activity had higher odds of obesity than those who did not (OR 1.44, 95% CI 1.26–1.65). Adults who reported vigorous recreational activity had lower odds of obesity (OR 0.61, 95% CI 0.53–0.71). The two measures point in opposite directions, which suggests that the type of activity matters.

Men had lower odds of obesity than women in both models (work model: OR 0.78, 95% CI 0.70–0.88; recreational model: OR 0.87, 95% CI 0.78–0.97). Age showed no clear association in the work model and a small negative association in the recreational model (OR 0.995 per year, 95% CI 0.992–0.998).

## Figure
![Figure 1: Odds ratios for obesity by type of vigorous activity](figure1.png)
Figure 1 shows the two odds ratios, with their 95% confidence intervals, on one scale so that the contrast between the two models is visible at a glance. The dashed line marks an odds ratio of 1 (no difference). Work activity sits to the right of the line (higher odds of obesity) and recreational activity sits to the left (lower odds), and neither interval crosses it.

## Limitations

1. Vigorous work activity reflects the physical demands of a person's job and not exercise as leisure, so the result may reflect occupation and other factors, such as income and education, which I did not adjust for.
2. The design is cross-sectional, so it cannot show cause. People with obesity may also do less vigorous recreational activity, which would reverse the direction of the link.
3. The analysis is unweighted, so the results describe this sample and not the US population.
4. Activity is self-reported.

## Next steps
Apply the survey weights and design to estimate results for the US population with confidence intervals, and add occupation, income and education to the models.
