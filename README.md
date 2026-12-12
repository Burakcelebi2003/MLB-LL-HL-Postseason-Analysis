# MLB-LL-HL-Postseason-Analysis
An MLB sabermetrics research project examining whether hitters with higher Low Leverage than High Leverage wRC+ perform worse in the postseason. The project uses SQL, R, MATLAB, and Python for data management, statistical testing, regression analysis, bootstrap validation, and data visualization.

MLB: Low Leverage vs. High Leverage Postseason Analysis

Project Overview

This project investigates the relationship between MLB hitters' regular-season performance under different leverage situations and their offensive production in the postseason.

The main objective is to determine whether players who perform better in Low Leverage situations than in High Leverage situations tend to have lower postseason offensive production.

The research covers the **2015–2026 MLB seasons** and includes players with at least one postseason plate appearance.

Research Question

**Do hitters with higher Low Leverage wRC+ than High Leverage wRC+ tend to produce lower offensive performance in the postseason?**

The project examines whether the difference between Low Leverage and High Leverage performance provides additional explanatory value beyond a player's overall regular-season wRC+.

Research Variables

| Variable | Description |
|---|---|
| Player ID | Unique player identifier |
| Player Name | Player name |
| Season | MLB season |
| Overall wRC+ | Regular-season overall wRC+ |
| LL wRC+ | Low Leverage wRC+ |
| HL wRC+ | High Leverage wRC+ |
| LL PA | Low Leverage plate appearances |
| HL PA | High Leverage plate appearances |
| Postseason wRC+ | Postseason offensive performance |
| Postseason PA | Postseason plate appearances |
| LL-HL Difference | LL wRC+ minus HL wRC+ |

Performance Groups

Players are classified into two groups:

- **LL > HL:** Low Leverage wRC+ is higher than High Leverage wRC+.
- **LL <= HL:** Low Leverage wRC+ is equal to or lower than High Leverage wRC+.

The LL-HL difference is also analyzed as a continuous variable.

Methodology

1. SQL – Data Management
- Database and table design using Microsoft SQL Server.
- Organization of player-season statistics.
- Integration of regular-season leverage statistics and postseason performance.
- Data extraction and CSV preparation.

2. R – Statistical Analysis
- Data cleaning and descriptive statistics.
- Welch's t-test and Mann–Whitney U test.
- Effect size analysis.
- Pearson and Spearman correlation analysis.
- Multiple linear regression models.
- Player-clustered standard errors.

3. MATLAB – Model Validation
- Independent regression analysis.
- Comparison of regression coefficients and model fit.
- Player-level cluster bootstrap.
- Bootstrap confidence intervals.
- Statistical robustness assessment.

4. Python – Data Visualization
- Performance group comparisons.
- LL-HL difference and postseason wRC+ relationship plots.
- Season-level performance visualizations.
- Regression model comparison.

Regression Models

Three regression models are examined:

Model 1:
Postseason wRC+ ~ LL-HL Difference

Model 2:
Postseason wRC+ ~ Overall wRC+

Model 3:
Postseason wRC+ ~ LL-HL Difference + Overall wRC+

The third model evaluates whether the LL-HL difference provides additional explanatory value after controlling for overall regular-season offensive performance.

Evaluation and Statistical Considerations

The analysis uses:

- p-values and confidence intervals
- Effect sizes
- R-squared and adjusted R-squared
- Player-level bootstrap confidence intervals
- Player-clustered standard errors

Repeated player-season observations are accounted for in the regression inference and bootstrap procedures.

The study focuses on players who appeared in the postseason. Therefore, findings should not automatically be generalized to all MLB hitters.


Research Objective

This project aims to explore whether differences in offensive performance across leverage situations are associated with postseason offensive production.

Rather than assuming that regular-season high-leverage performance directly translates into postseason success, the analysis examines this relationship through statistical testing, regression modeling, and robustness analysis.
