pacman::p_load(readxl, tidyverse)

data_sum <- read_excel("data/FEMALE_DATA_edited.xlsx", sheet = 1) # there is also an unedited excel file raw from carl
data_all <- read_excel("data/FEMALE_DATA_edited.xlsx", sheet = 2)

lab <- read_excel("data/Female red blood cells with date.xlsx", sheet = 1)
summary(as.factor(data_sum$lifespan))

# make a file with info on data
samples <- data_sum %>% select(c("Female", "DNA year")) %>% filter(!is.na(`DNA year`))
length(unique(samples$Female))
# select only the one with selected sample
merge <- unique(inner_join(samples, lab, by = c("Female", "DNA year")))
names(merge) <- c("id", "year", "month", "day", "box", "address")

# id, year, age, mass, clutch, clutch data
data_all$year <- as.numeric(data_all$year)
data <- left_join(merge, data_all[,c("id", "Year.x", "age", "exact", "lifespan", "mass", "clutch", "date")], by = c("id", "year"= "Year.x")) %>% unique()

data[data == "NA"] <- NA
data <- unique(data)


# need to correct things manually:
# H166194 year 2003-2004 and correct her body mass to 970 (went from 970-971 etc probably copying error)
# H166195_2004 year 2003-2004 correct
# H167395_2006 year 2005-2006 correct
# H167473_2006 year 2005-2006 correct
# H167489_2006 year 2005-2006 correct
# H167497_2006 and age was wrong in row 847 (said 1, should be 2)
# H167513_2007 laid two clutches
# H167543_2006 year 2005-2006 correct
# for H167547_2007 it's the other way around: year.x matches but year is different and has two different records of BW
# H166105_2004
# H167481_2006


# decisions:
# could take out H171930 - no fitness data of that year, do have exact age but only clutch data from year before
# could take out H167383 (exact), H167391 (exact), H167394 (exact), H167399 (exact), H167401 (not exact), H167457 (not exact), 
#   H169554 (not exact), H169567 (exact), H169590 (not exact), H169660 (exact), H169694 (not exact),
#   H169726 (exact and nest), H174182 (exact), no fitness data