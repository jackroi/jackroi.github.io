+++
date = '2024-01-24'
draft = false
title = 'Trail Running Analysis'
subtitle = 'What 5.7 million race results say about finishing times'
context = "University project, Ca' Foscari University of Venice, 2024"
description = 'A statistical analysis of 5.7 million results from 39,000 trail and ultra-trail races: how well the race and the runner predict the finishing time, and why the race itself explains so much of what the models miss.'

[[links]]
name = 'Full analysis'
url = 'https://jackroi.github.io/trail-running-analysis/time.html'

[[links]]
name = 'Code'
url = 'https://github.com/jackroi/trail-running-analysis'
+++

How long will a trail race take? Distance is the obvious answer, but trail races also differ in how much they climb, the terrain, the weather and who runs them. This project models the finishing time of about **5.7 million results from 39,000 trail and ultra-trail races** held between 2013 and 2022, from 2 km races to multi-day ultras of over 500 km, and asks which factors matter, by how much, and how accurate a prediction can be.

I started it as the final project of the *Statistical Inference and Learning* course at Ca' Foscari University of Venice. It is written in R, as a set of R Markdown notebooks.

{{< figure src="time-distance.png" alt="Scatter plot of finishing time against race distance, both on log scales, for a sample of runners. The points form a narrow band that rises along a straight line, from about 20 minutes at 3 km to about 50 hours at 250 km, with vertical clusters at common distances such as 50 and 100 km." caption="Finishing time against distance for a sample of 40,000 runners, with the fit of the distance-only model. On log scales the relation is almost a straight line." >}}

## The data

I scraped the results and the race details from the website of [ITRA](https://itra.run), the International Trail Running Association, and added the weather of each race day from a historical weather API. Each row is one runner in one race: the race's distance, elevation gain and loss, highest point, longest climb, terrain (share of road, track and path) and weather, and the runner's time, rank, age, gender and nationality.

A large part of the work was cleaning the data, one variable at a time. There were impossible dates, negative elevation gains, elevation gains reported in feet or multiplied by ten, finish times of zero, and many missing values. The full cleaning is in [its own notebook](https://jackroi.github.io/trail-running-analysis/dataset-analysis.html).

Elevation gain is strongly correlated with distance, since longer races climb more. So the models use a derived variable instead: the residual of elevation gain after a regression on distance. It means *more or less climbing than usual for this distance*, and it is uncorrelated with distance, which keeps the coefficients readable.

## Models

All the models predict the log of the time, which turns the multiplicative effects (a hilly course is a percentage slower, not a fixed number of minutes slower) into additive ones:

- a **baseline** with the log of the distance only;
- a linear model with **stepwise selection** (AIC) over 27 candidate terms, including polynomials and interactions with distance;
- **ridge** and **lasso** regression, with the penalty chosen by cross-validation;
- a **GAM** with smoothing splines on the continuous predictors;
- two **mixed-effects models** with a random intercept for each race (more on these below).

A quarter of the races are held out as a test set. The split, and the cross-validation folds, keep whole races together: runners of the same race share the course and the conditions, and splitting a race between training and test data would make the errors look better than they are.

| Model | Test MAPE | Test RMSE |
| --- | ---: | ---: |
| Distance only | 23.5% | 3.70 h |
| Stepwise | 17.8% | 4.10 h |
| Ridge | 18.6% | 3.02 h |
| Lasso | 17.8% | **2.77 h** |
| GAM | **17.7%** | 3.08 h |
| Mixed model, stepwise predictors | 17.8% | 2.80 h |
| Mixed model, short formula | 18.4% | 3.13 h |

Distance alone explains 86% of the variance of the log of the time and gets within 23.5% of the real time on average. Everything else together brings that to about 18%. The lasso, the GAM and the mixed model are the best, with very similar errors. The stepwise model has a good average error but the worst RMSE: its polynomial terms extrapolate badly on races unlike the training ones, and a few predictions are far off.

## The race matters more than the model

The remaining error is not random noise. Of the variance the predictors don't explain, **42% is shared by the runners of the same race**: the conditions on the day, the technicality of the course, the strength of the field, and errors in the data, none of which the dataset describes. An ordinary linear model treats the 5.7 million results as independent, and so it overstates its own precision. A mixed model with a random intercept per race accounts for this, and its standard errors are a median **3.4 times larger** than those of the linear model.

The mixed model also estimates each race's effect: how much slower or faster its runners are than its characteristics predict. Nine races in ten are between 20% faster and 30% slower than predicted, but the tails are revealing.

{{< figure src="race-effects.png" alt="Histogram of race effects on a log scale, peaked at 1× and mostly between 0.75× and 1.5×. Labelled races in the tails: a 160 km hike with one finisher at about 0.25×, the elite men's race of the European off-road championships at about 0.5×, a 100 km walking challenge at about 2.4×, a half vertical kilometer at about 3×, and one loop of a backyard ultra at about 5×." caption="Race time compared with the prediction for the 13,886 training races, with some examples from the tails." >}}

The slowest races are mostly not classic trail races: backyard ultras (where the listed distance is a single loop, but runners keep going for many), vertical kilometers, walking challenges. Among the fastest are elite championships, where the effect comes from the field rather than the course, and some clearly wrong entries, such as a "160 km hike" with one finisher. So beyond prediction, the race effects are a good tool to find the data that doesn't belong.

## Who is running

With the same race characteristics, the model also estimates how the time differs with the runner's gender and continent. Since these variables interact with distance, the gap changes with the length of the race.

{{< figure src="runner-effects.png" alt="Dot plot of the percentage difference in finishing time compared with European men, at 20, 50 and 100 km. Women: about +16% at 20 km, +13% at 50 km and +10% at 100 km. Asia: +40%, +26%, +17%. Africa: +22%, +12%, +4%. South America: +10%, +7%, +4%. North America: +8%, +1%, −4%. Oceania: +4%, 0%, −3%. All the gaps narrow as the distance grows." caption="Difference in finishing time compared with European men, at three race distances, from the stepwise model." >}}

Women's times are about 16% longer than men's at 20 km and 10% longer at 100 km, and all the gaps narrow as the distance grows. These are associations, not measures of ability. The runners of each group are not a random sample: they choose which races to enter, and many run mostly in their own region, so the gaps say as much about who travels to which race as about how fast they are.

Race winners are easier to predict than the average runner, since they are a more homogeneous group. For them the test error goes from 19.2% with distance only to 14.1%.

## Two side analyses

**ITRA points.** ITRA rates each race from 0 to 6 points. Since 2019 it has published the rule: the *km-effort* of a race (its distance plus its elevation gain divided by 100) mapped to the points with fixed thresholds. Before 2019, the points were assigned in a different way, and a single model for all the years would mix the two systems.

{{< figure src="itra-rule.png" alt="Bar chart of the share of races whose ITRA points match the published km-effort rule, by year. From 2014 to 2018 the share grows from 46% to 60%. From 2019 to 2022 it is between 88% and 91%." caption="Share of races whose points match the published km-effort rule, by year (2013, with five races, is left out)." >}}

On the races from 2019 on, a multinomial model learns the points from the data with 86% accuracy, and an ordinal (proportional odds) model on the km-effort recovers thresholds close to the published ones.

**Runners who don't finish.** A logistic model ranks the runners by their risk of not finishing with an AUC of 0.74, but it can't tell who will drop out. The number of dropouts per race varies far more than a Poisson model allows, and count models with overdispersion reduce the error from 10.9 to 8.5 dropouts per race.

## Limitations

- The data is observational. The effect of each race characteristic includes everything that comes with it: longer races, for example, attract more experienced runners.
- The biggest missing piece is the level of each runner, which is likely the largest source of the remaining error.
- The weather was looked up by city name, and a few cities were geocoded to the wrong place.
- For time and memory, the models are fitted on a 20% sample of the training results (about 440,000 rows).

## Code

The code is [on GitHub](https://github.com/jackroi/trail-running-analysis), with the rendered notebooks: the [finishing time analysis](https://jackroi.github.io/trail-running-analysis/time.html), the [data cleaning](https://jackroi.github.io/trail-running-analysis/dataset-analysis.html), the [ITRA points](https://jackroi.github.io/trail-running-analysis/itra-points.html) and the [dropouts](https://jackroi.github.io/trail-running-analysis/dnf.html). The R environment is pinned with renv and runs in Docker, so the whole analysis can be reproduced from the raw data. The dataset itself isn't published, since it contains personal data of the runners.
