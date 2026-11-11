# Predictive maintenance: machine-failure classification in R

Comparison of five classifiers that predict whether an industrial machine will fail, from five sensor readings. The best model, gradient boosting with LightGBM, catches 82% of failures on unseen data with 64% precision.

Team machine-learning project at Grenoble INP – Génie Industriel (February 2026). The report is written in French.

## Data

10,000 machine records with air temperature, process temperature, rotational speed, torque, tool wear and a failure flag. Only about 3.4% of records are failures, so accuracy alone says little: always predicting "no failure" already scores 96.6%.

The data file was provided with the course. It matches the AI4I 2020 Predictive Maintenance Dataset (S. Matzka, UCI Machine Learning Repository), with renamed columns.

## Method

1. **Cleaning:** 18 contradictory rows removed (a failure type recorded with no failure), leaving 9,982. Identifier columns, product type and the five failure-type columns dropped; the last ones would leak the answer.
2. **Split and scaling:** stratified 80/20 split; centring and scaling fitted on the training set only.
3. **Class imbalance:** SMOTE oversampling of failures, applied to the training set only.
4. **Models and tuning:** grid search with 10-fold cross-validation repeated 3 times (`caret`), or built-in cross-validation for the boosting libraries.
5. **Evaluation:** accuracy, precision, recall and F1 on the untouched test set (1,995 machines, 67 failures).

| Model | Library | Selected hyperparameters |
| --- | --- | --- |
| k-nearest neighbours | caret | k = 1 |
| SVM, radial kernel | kernlab | C = 10, sigma = 0.5 |
| Random forest | randomForest | mtry = 2, 500 trees |
| XGBoost | xgboost | depth 6, learning rate 0.1 |
| LightGBM | lightgbm | 31 leaves, learning rate 0.1 |

## Results on the test set

| Model | Accuracy | Precision | Recall | F1 |
| --- | --- | --- | --- | --- |
| k-nearest neighbours | 0.955 | 0.388 | 0.597 | 0.471 |
| SVM | 0.943 | 0.349 | 0.791 | 0.484 |
| Random forest | 0.974 | 0.581 | 0.806 | 0.675 |
| XGBoost | 0.975 | 0.598 | 0.821 | 0.692 |
| **LightGBM** | **0.978** | **0.640** | **0.821** | **0.719** |

- LightGBM finds 55 of the 67 failures and raises 31 false alarms on 1,928 healthy machines.
- Torque and rotational speed are the most important variables. Failures concentrate above 2,250 rpm with torque below 20 Nm, and above 60 Nm with speed below 1,500 rpm.
- A random forest trained on those two variables alone drops to 0.879 accuracy, so the other sensors still carry information.

## Run it

Requires R (4.x) and a LaTeX distribution for the PDF output (for example `tinytex::install_tinytex()`).

```r
source("install.R")                 # installs the packages listed below
rmarkdown::render("Projet.Rmd")     # trains all models and builds the PDF report (French)
```

Training runs the full grid searches, so expect several minutes. Fitted models are saved as `.rds` files in the project folder and are ignored by git.

Packages: `caret`, `ggplot2`, `smotefamily`, `kernlab`, `randomForest`, `xgboost`, `lightgbm`, `tidyr`, `rmarkdown`, `knitr`.

## Repository layout

```
Projet.Rmd                   full analysis: cleaning, SMOTE, tuning, evaluation
Projet.Rproj                 RStudio project file
maintenance_predictive.csv   dataset
install.R                    package installation
```

## Limits

- Hyperparameters were selected on accuracy; on data this imbalanced, selecting on F1 or recall would fit the goal better.
- The classification threshold is fixed at 0.5 and was not tuned to trade false alarms against missed failures.
- Results come from a single train/test split with a fixed seed.

## Team

Built by a team of four students; Ahmed Rashed is the member publishing this repository.

## Licence

MIT for the code (see `LICENSE`). The dataset keeps its original licence.
