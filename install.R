# Installs the R packages used by Projet.Rmd.
pkgs <- c("rmarkdown", "knitr", "ggplot2", "caret", "smotefamily", "kernlab",
          "randomForest", "xgboost", "lightgbm", "tidyr")
missing <- setdiff(pkgs, rownames(installed.packages()))
if (length(missing) > 0) install.packages(missing, repos = "https://cran.r-project.org")
