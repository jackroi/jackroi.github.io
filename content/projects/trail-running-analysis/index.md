+++
date = '2024-01-24'
draft = false
title = 'Trail Running Analysis'
subtitle = 'What 5.7 million race results say about finishing times'
context = "University project, Ca' Foscari University of Venice, 2024"
description = 'A statistical analysis of 5.7 million results from 39,000 trail and ultra-trail races: how well the race and the runner predict the finishing time of every runner and of the winner, and why the race itself explains so much of what the models miss.'

[[links]]
name = 'Full analysis'
url = 'https://jackroi.github.io/trail-running-analysis/time.html'

[[links]]
name = 'Code'
url = 'https://github.com/jackroi/trail-running-analysis'
+++

How long will a trail race take? Distance is the obvious answer, but trail races also differ in how much they climb, the terrain, the weather and who runs them. This project starts from about **5.7 million results of 39,000 trail and ultra-trail races** held between 2013 and 2022, from 2 km races to multi-day ultras of over 500 km. It models the finishing time of the runners and of the race winners, and asks which factors matter, by how much, and how accurate a prediction can be.

I started it as the final project of the *Statistical Inference and Learning* course at Ca' Foscari University of Venice. It is written in R, as a set of R Markdown notebooks.

{{< figure src="time-distance.png" alt="Scatter plot of finishing time against race distance, both on log scales, for a sample of runners. The points form a narrow band that rises along a straight line, from about 20 minutes at 3 km to about 50 hours at 250 km, with vertical clusters at common distances such as 50 and 100 km." caption="Finishing time against distance for a sample of 40,000 runners, with the fit of the distance-only model. On log scales the relation is almost a straight line." >}}

## The data

I scraped the results and the race details from the website of [ITRA](https://itra.run), the International Trail Running Association, and added the weather of each race day from a historical weather API. Each row is one runner in one race: the race's distance, elevation gain and loss, highest point, longest climb, terrain (share of road, track and path) and weather, and the runner's time, rank, age, gender and nationality.

A large part of the work was cleaning the data, one variable at a time. There were impossible dates, negative elevation gains, elevation gains reported in feet or multiplied by ten, finish times of zero, and many missing values. The full cleaning is in [its own notebook](https://jackroi.github.io/trail-running-analysis/dataset-analysis.html).

Not every race has the full elevation profile (highest point, longest climb) or the weather, so the models use the **2.95 million results** with no missing values.

Elevation gain is strongly correlated with distance, since longer races climb more. So the models use a derived variable instead: the residual of elevation gain after a regression on distance. It means *more or less climbing than usual for this distance*, and it is uncorrelated with distance, which keeps the coefficients readable.

## Models

All the models predict the log of the time, which turns the multiplicative effects (a hilly course is a percentage slower, not a fixed number of minutes slower) into additive ones:

- a **baseline** with the log of the distance only;
- a linear model with **stepwise selection** (BIC) over 27 candidate terms, including polynomials and interactions with distance;
- **ridge** and **lasso** regression, with the penalty chosen by cross-validation;
- a **GAM** with smoothing splines on the continuous predictors;
- two **mixed-effects models** with a random intercept for each race (more on these below).

A quarter of the races, with 734,000 results, are held out as a test set, and all of them are used to measure the errors. The split, and the cross-validation folds, keep whole races together: runners of the same race share the course and the conditions, and splitting a race between training and test data would make the errors look better than they are.

The models are trained on all the other 2.2 million results, from about 14,200 races.

The main measure of error is relative: the MAPE, the average error as a percentage of the real time. Finishing times go from under an hour to several days, and the errors grow with the time, so errors in hours mostly measure the longest races. Squared errors such as the RMSE, a common default, make this worse: a handful of long ultras, some with wrong data or unusual formats, would dominate them. And the models predict the median time, which is what absolute errors reward, not squared ones. So the table shows the MAPE, the average error in hours and minutes (MAE), and the largest single error in hours.

| Model | Test MAPE | Test MAE (h:mm) | Largest error |
| --- | ---: | ---: | ---: |
| Distance only | 23.5% | 2:03 | 100 h |
| Stepwise | **17.8%** | **1:34** | 836 h |
| Ridge | 18.6% | 1:37 | 152 h |
| Lasso | 17.9% | **1:34** | 88 h |
| GAM | 17.9% | 1:35 | 106 h |
| Mixed model, stepwise predictors | 18.0% | 1:35 | **76 h** |
| Mixed model, short formula | 18.6% | 1:40 | 82 h |

Distance alone explains 86% of the variance of the log of the time and gets within 23.5% of the real time on average. Everything else together brings that to about 18%. The four best models are within a quarter of a point of MAPE. The stepwise model has the lowest, but its polynomial terms extrapolate badly on races unlike the training ones: for a 638 km race it predicts more than 1,000 hours, against a real time of 179. The lasso is the best model overall: as accurate on average, without the extreme misses.

## The race matters more than the model

The remaining error is not random noise. Of the variance the predictors don't explain, **44% is shared by the runners of the same race**: the conditions on the day, the technicality of the course, the strength of the field, and errors in the data, none of which the dataset describes. An ordinary linear model treats every result as independent, and so it overstates its own precision. A mixed model with a random intercept per race accounts for this, and its standard errors are a median **7.4 times larger** than those of the linear model. The race characteristics are the most affected: they are the same for every runner of a race, so their information comes from 14,000 races, not from 2.2 million results.

The mixed model also estimates each race's effect: how much slower or faster its runners are than its characteristics predict. Nine races in ten are between 20% faster and 35% slower than predicted, but the tails are revealing.

{{< figure src="race-effects.png" alt="Histogram of race effects on a log scale, peaked at 1× and mostly between 0.75× and 1.5×. Labelled races in the tails: a 160 km hike with one finisher at about 0.25×, the elite men's race of the European off-road championships at about 0.5×, a 100 km walking challenge at about 2.4×, a half vertical kilometer at about 3.4×, and one loop of a backyard ultra at about 8×." caption="Race time compared with the prediction for the 14,238 training races, with some examples from the tails." >}}

The slowest races are mostly not classic trail races: backyard ultras (where the listed distance is a single loop, but runners keep going for many), vertical kilometers, walking challenges. Among the fastest are elite championships, where the effect comes from the field rather than the course, and some clearly wrong entries, such as a "160 km hike" with one finisher. So beyond prediction, the race effects are a good tool to find the data that doesn't belong.

## Who is running

With the same race characteristics, the model also estimates how the time differs with the runner's gender and continent. Since these variables interact with distance, the gap changes with the length of the race.

{{< figure src="runner-effects.png" alt="Dot plot of the percentage difference in finishing time compared with European men, at 20, 50 and 100 km. Women: about +16% at 20 km, +13% at 50 km and +10% at 100 km. Asia: +40%, +26%, +17%. Africa: +22%, +12%, +5%. South America: +10%, +7%, +4%. North America: +8%, +1%, −3%. Oceania: +4%, 0%, −3%. All the gaps narrow as the distance grows." caption="Difference in finishing time compared with European men, at three race distances, from the stepwise model." >}}

Women's times are about 16% longer than men's at 20 km and 10% longer at 100 km, and all the gaps narrow as the distance grows. These are associations, not measures of ability. The runners of each group are not a random sample: they choose which races to enter, and many run mostly in their own region, so the gaps say as much about who travels to which race as about how fast they are.

## The winners

The second half of the analysis models the time of the winner of each race. It is a different problem: one row per race instead of hundreds, about 18,800 races with complete data, and a far more homogeneous group of runners. A few races list more than one winner, from ties to group events where everyone is ranked first, so each race keeps only its fastest result. The test set has the winners of the same test races as the average runner, so the two analyses are measured on the same races, and the models are trained on the winners of the other 14,000 races.

{{< figure src="winners.png" alt="Scatter plot of winning time against race distance, both on log scales, with two fitted lines. The line for the winners runs below the line for all the runners, and the two get slightly closer at longer distances: winners are about 39% faster than the typical runner at 10 km and about 33% faster at 100 km." caption="Winning time against distance for the 14,000 training races, with the distance-only fits for the winners and for all the runners." >}}

Distance alone explains 92% of the variance of the log of the winning time, against 86% for all the runners, and the stepwise model reaches 96% on the training data. The two distance-only fits also show how far ahead the winners are: about 39% faster than the typical runner at 10 km, and about 33% faster at 100 km. The winning time grows slightly faster with distance than the typical time, so the gap narrows in longer races.

| Model | Test MAPE | Test MAE (h:mm) |
| --- | ---: | ---: |
| Distance only | 18.0% | 1:28 |
| Stepwise | **13.3%** | **1:06** |
| Lasso | 13.5% | 1:08 |

The winning time is easier to predict: the error drops to about 13%, against about 18% for the average runner. The winner model is also simpler. Stepwise selection keeps 27 coefficients instead of 40, with only the interaction between distance and continent, and the lasso sets 30 of its 48 coefficients to zero, against 28 for all the runners. With one row per race there is less data to support a complex model, and less need for one: the strongest runner of each race varies much less than the whole field.

The main coefficients are close to the ones of the average runner, with a few clear associations. Winning times are about 0.4% longer for every degree of maximum temperature, so a race on a 30 °C day is about 4% slower than the same race at 20 °C. And they are about 0.4% longer for every year of age of the winner. As for the average runner, these are associations: an older winner, for example, may also mean a smaller or less competitive field.

### Comparing like with like

Comparing the two errors takes some care. The test sets have the same races, but the winners have one row per race, while the average runner has one row per finisher, and short races have many more finishers. So long races weigh more for the winners: races over 100 km are 16% of the winner test set, and 9% of the runner one.

| Test set (lasso) | MAPE | RMSE (h:mm) |
| --- | ---: | ---: |
| Average runner, every result | 17.9% | 2:46 |
| Average runner, each race once | 18.4% | 3:28 |
| Winners | 13.5% | 2:56 |

On the relative error the winners are clearly easier to predict, however the races are weighted. The RMSE in hours says the opposite, 2 h 56 min for the winners against 2 h 46 min for the average runner, but that only reflects the mix of races: weighted the same way, the average runner's RMSE is 3 h 28 min. Errors in hours grow with the length of the race, and squaring them lets a few ultras dominate. On the winner test set, the races over 100 km make up 86% of the squared error, and the worst 1% of the predictions alone 68%.

The biggest misses are all on races of about 300 km or more. There are only 75 of them among the 14,000 training races, so the model extrapolates. One isn't even a non-stop race: the Annapurna Mandala Trail, 293 km won in 27 hours, is run in 10 stages, and the dataset has no way to tell stage races apart.

The mixed model of the previous sections doesn't apply here, since there is only one winner per race. It would need to group the editions of the same race across the years, which are different races in the dataset.

## Limitations

- The data is observational. The effect of each race characteristic includes everything that comes with it: longer races, for example, attract more experienced runners.
- The biggest missing piece is the level of each runner, which is likely the largest source of the remaining error.
- The weather was looked up by city name, and a few cities were geocoded to the wrong place.
- Some races are not classic trail races, such as backyard ultras, vertical kilometers and stage races, and the dataset doesn't mark them.

## Code

The code is [on GitHub](https://github.com/jackroi/trail-running-analysis), with the rendered notebooks of the [finishing time analysis](https://jackroi.github.io/trail-running-analysis/time.html) and of the [data cleaning](https://jackroi.github.io/trail-running-analysis/dataset-analysis.html). The R environment is pinned with renv and runs in Docker, so the whole analysis can be reproduced from the raw data.
