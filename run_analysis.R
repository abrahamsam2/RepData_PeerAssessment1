features <- read.table("UCI HAR Dataset/features.txt",
                       col.names = c("Index", "FeatureName")) 
activity_labels <- read.table("UCI HAR Dataset/activity_labels.txt",
                              col.names = c("ActivityID", "ActivityName"))
X_train <- read.table("UCI HAR Dataset/train/X_train.txt")
y_train <- read.table("UCI HAR Dataset/train/y_train.txt",
                      col.names = "Activity")
subject_train <- read.table("UCI HAR Dataset/train/subject_train.txt",
                            col.names = "Subject")
X_test <- read.table("UCI HAR Dataset/test/X_test.txt")
y_test <- read.table("UCI HAR Dataset/test/y_test.txt",
                     col.names = "Activity")
subject_test <- read.table("UCI HAR Dataset/test/subject_test.txt",
                           col.names = "Subject") 
#load each file of the unzipped files to R

x <- rbind(X_train, X_test)
y <- rbind(y_train, y_test)
subject <- rbind(subject_train, subject_test)
#combine both the train and test measurement datasets 
#combine both the test and train activity ID vector
#combine both the test and train subject ID
merged_data <- cbind(subject, y, x)
#merge the subject ID, activity ID and measurement datasets
colnames(merged_data) [3:ncol(merged_data)] <- features$FeatureName
#replace the R assigned column names of the measurement dataset with the names from feature vector
new_data <- select(merged_data, Subject, Activity, matches("mean\\(\\)|std\\(\\)"))
#select the relevant columns from the dataset 

new_data$Activity <- factor(
  new_data$Activity,
  levels = activity_labels$ActivityID,
  labels = activity_labels$ActivityName
) #Uses descriptive activity names to name the activities in the data set 

library(dplyr)

colnames(new_data) <- colnames(new_data) %>%
  gsub("\\(\\)", "", .) %>%
  gsub("-", "", .) %>%
  gsub("^t", "Time", .) %>%
  gsub("^f", "Frequency", .) %>%
  gsub("Acc", "Accelerometer", .) %>%
  gsub("Gyro", "Gyroscope", .) %>%
  gsub("Mag", "Magnitude", .) %>%
  gsub("BodyBody", "Body", .) 
#Appropriately labels the data set with descriptive variable names. 

library(dplyr)

tidy_data <- new_data %>%
  group_by(Subject, Activity) %>%
  summarise(across(everything(), mean), .groups = "drop") 
#summarize across several groups 
write.table(tidy_data,
            "tidy_data.txt",
            row.names = FALSE)

