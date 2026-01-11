## run_analysis.R
## Getting and Cleaning Data Course Project
## Author: (put your name here)
##
## This script:
## 1) Downloads and unzips the UCI HAR dataset (if needed)
## 2) Merges training and test sets
## 3) Extracts only mean() and std() measurements
## 4) Uses descriptive activity names
## 5) Labels variables with descriptive names
## 6) Creates a tidy dataset with the average of each variable for each activity and subject

run_analysis <- function() {
  
  ## ----------------------------
  ## 0) Download / unzip dataset
  ## ----------------------------
  url  <- "https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip"
  zipf <- "UCI_HAR_Dataset.zip"
  data_dir <- "UCI HAR Dataset"
  
  if (!file.exists(data_dir)) {
    if (!file.exists(zipf)) {
      message("Downloading dataset...")
      download.file(url, destfile = zipf, mode = "wb")
    }
    message("Unzipping dataset...")
    unzip(zipf)
  }
  
  ## Helper to build paths
  p <- function(...) file.path(data_dir, ...)
  
  ## ----------------------------
  ## 1) Read supporting metadata
  ## ----------------------------
  features <- read.table(p("features.txt"), stringsAsFactors = FALSE)
  feature_names <- features$V2
  
  activity_labels <- read.table(p("activity_labels.txt"), stringsAsFactors = FALSE)
  colnames(activity_labels) <- c("activity_id", "activity_name")
  
  ## ------------------------------------------------------
  ## 2) Identify columns with mean() or std() (ONLY those)
  ##    (This excludes meanFreq() by design)
  ## ------------------------------------------------------
  wanted_idx <- grep("mean\\(\\)|std\\(\\)", feature_names)
  wanted_names <- feature_names[wanted_idx]
  
  ## --------------------------------
  ## 3) Read train and test datasets
  ## --------------------------------
  x_train <- read.table(p("train", "X_train.txt"))
  y_train <- read.table(p("train", "y_train.txt"))
  s_train <- read.table(p("train", "subject_train.txt"))
  
  x_test  <- read.table(p("test",  "X_test.txt"))
  y_test  <- read.table(p("test",  "y_test.txt"))
  s_test  <- read.table(p("test",  "subject_test.txt"))
  
  ## Assign original feature names
  colnames(x_train) <- feature_names
  colnames(x_test)  <- feature_names
  
  ## Keep only mean()/std() columns
  x_train <- x_train[, wanted_idx]
  x_test  <- x_test[, wanted_idx]
  
  ## Name id columns
  colnames(y_train) <- "activity_id"
  colnames(y_test)  <- "activity_id"
  colnames(s_train) <- "subject"
  colnames(s_test)  <- "subject"
  
  ## ----------------------------
  ## 4) Merge train + test (rows)
  ## ----------------------------
  x_all <- rbind(x_train, x_test)
  y_all <- rbind(y_train, y_test)
  s_all <- rbind(s_train, s_test)
  
  ## Combine into one data frame
  data_all <- cbind(s_all, y_all, x_all)
  
  ## --------------------------------------------
  ## 5) Use descriptive activity names (factor)
  ## --------------------------------------------
  data_all$activity <- activity_labels$activity_name[match(data_all$activity_id,
                                                           activity_labels$activity_id)]
  data_all$activity <- factor(data_all$activity, levels = activity_labels$activity_name)
  
  ## Drop numeric activity_id (no longer needed)
  data_all$activity_id <- NULL
  
  ## --------------------------------------------
  ## 6) Label variables with descriptive names
  ## --------------------------------------------
  clean_names <- names(data_all)
  
  ## Only clean measurement columns (leave subject/activity intact)
  meas <- setdiff(clean_names, c("subject", "activity"))
  
  ## Make names more descriptive and remove punctuation
  meas2 <- meas
  meas2 <- gsub("^t", "Time", meas2)                    # time domain
  meas2 <- gsub("^f", "Frequency", meas2)               # frequency domain
  meas2 <- gsub("Acc", "Accelerometer", meas2)
  meas2 <- gsub("Gyro", "Gyroscope", meas2)
  meas2 <- gsub("Mag", "Magnitude", meas2)
  meas2 <- gsub("BodyBody", "Body", meas2)              # fix duplicated word
  
  meas2 <- gsub("-mean\\(\\)", "Mean", meas2)
  meas2 <- gsub("-std\\(\\)",  "Std",  meas2)
  
  meas2 <- gsub("\\(|\\)", "", meas2)                   # remove parentheses
  meas2 <- gsub("-", "", meas2)                         # remove dashes
  
  ## Ensure unique names
  meas2 <- make.unique(meas2)
  
  ## Apply cleaned names back
  names(data_all)[match(meas, names(data_all))] <- meas2
  
  ## ------------------------------------------------------------
  ## 7) Create second tidy dataset: average of each variable
  ##    for each activity and each subject
  ## ------------------------------------------------------------
  tidy <- aggregate(. ~ subject + activity, data = data_all, FUN = mean)
  
  ## Sort for nice output (optional but tidy)
  tidy <- tidy[order(tidy$subject, tidy$activity), ]
  
  ## ----------------------------
  ## 8) Write output file
  ## ----------------------------
  write.table(tidy, file = "tidy_data.txt", row.name = FALSE)
  
  message("Done. Output written to: tidy_data.txt")
  invisible(tidy)
}

## Run when sourcing the script (so it works by just running source("run_analysis.R"))
run_analysis()

