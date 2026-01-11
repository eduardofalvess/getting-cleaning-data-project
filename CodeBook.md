# CodeBook.md

## Source Data
Human Activity Recognition Using Smartphones Dataset (UCI HAR Dataset)

- Original description: http://archive.ics.uci.edu/ml/datasets/Human+Activity+Recognition+Using+Smartphones
- Project zip used in the course:
  https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip

## Files Used
- `features.txt`: Feature (variable) names for the sensor signals.
- `activity_labels.txt`: Mapping from activity id (1–6) to descriptive activity name.
- `train/X_train.txt`, `train/y_train.txt`, `train/subject_train.txt`
- `test/X_test.txt`, `test/y_test.txt`, `test/subject_test.txt`

## Study Design / Data Collection
Data were collected from accelerometer and gyroscope signals of a Samsung Galaxy S smartphone for 30 subjects performing 6 activities.

## Transformations Performed (run_analysis.R)
1. **Merged** training and test sets using `rbind()` to form one dataset.
2. **Extracted** only the measurements containing `mean()` or `std()` in the feature names:
   - Selection rule: `grep("mean\\(\\)|std\\(\\)", features)`
   - Note: this intentionally excludes `meanFreq()`.
3. **Replaced activity ids** with **descriptive activity names** using `activity_labels.txt`.
4. **Cleaned variable names** to be more descriptive:
   - Prefix `t` → `Time`
   - Prefix `f` → `Frequency`
   - `Acc` → `Accelerometer`
   - `Gyro` → `Gyroscope`
   - `Mag` → `Magnitude`
   - `BodyBody` → `Body`
   - `-mean()` → `Mean`
   - `-std()` → `Std`
   - Removed parentheses `()` and dashes `-`
   - Ensured uniqueness with `make.unique()`
5. **Created a second tidy dataset** with the **average of each variable** for each `subject` and `activity` using `aggregate()`.

## Output Data: tidy_data.txt
- Written to `tidy_data.txt` in the working directory.
- Each row is one `(subject, activity)` pair.
- Each measurement column is the mean of that variable across all observations for that subject and activity.
- Expected dimensions:
  - 30 subjects × 6 activities = **180 rows**
  - 66 selected measurements + subject + activity = **68 columns**

## Variables in tidy_data.txt
- `subject`: integer subject identifier (1–30)
- `activity`: activity name (factor with 6 levels)
- Remaining columns: averaged sensor measurements (means of mean()/std() variables), with descriptive names as described above.
