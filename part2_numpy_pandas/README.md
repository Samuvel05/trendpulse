# Part 2: NumPy and Pandas Data Wrangling

This notebook loads the TrendPulse trending-video files into NumPy arrays and Pandas DataFrames,
inspects and cleans them, and answers questions with filtering, grouping, merging and concatenation.

## Data source
The files follow the schema of the public *Trending YouTube Video Statistics* dataset (Kaggle).
The files used here are **synthetic** (made by the programme team), so the patterns found are
findings about this dataset, not facts about real YouTube.
Files used (in `data/`): `USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, `categories.csv`.
The notebook runs offline from this folder. It does not read any file from another Part.

## How to install and run
1. `pip install -r requirements.txt`
2. Open `part2_numpy_pandas.ipynb` in Google Colab. The first cell clones this repository and moves
   into this folder so that `data/` is found. Locally, put the 4 CSV files in `data/` and skip that cell.
3. Run Runtime > Restart and run all.

The Tasks are not in numeric order in the notebook, because Task 5 (filtering) needs the cleaned data
(Task 6) and the category names (Task 7).

## What was done
Tasks 1, 4, 5, 6, 7, 8 and 10 are done. Tasks 2 (engagement score), 3 (reshape and broadcasting) and
9 (days to trend and trending lifespan) were **not attempted**. Because there is no engagement score,
there are no engagement-score weights to report, the top-20 list in Task 5(b) is replaced by the 20
most viewed records, and the aggregation in Task 8 uses views and likes only.

## Data-quality issues and decisions
| Issue | Decision |
|---|---|
| `trending_date` stored as text, year.day.month (`17.14.11` is 14 November 2017) | parsed with `%y.%d.%m` |
| `likes` blank in 12 records (0.03%) | filled with the median: very few rows, no record lost |
| `comment_count` blank in 36 records (0.08%) | filled with the median |
| `description` blank in 1,624 records (3.51%) | filled with "No description" (it is text) |
| Duplicates | a duplicate is the same `video_id` on the same `trending_date` in the same country; 230 were removed (first row kept) |
| Ratings disabled: likes and dislikes are not available | kept; likes are not reliable for these records |

Blank values were not replaced by 0, because 0 would wrongly mean "nobody liked or commented".

## Counts
Loaded: US 16,080, GB 15,075, IN 15,075 (46,230). After removing 230 duplicates: 46,000 rows
(US 16,000, GB 15,000, IN 15,000). The category merge is a left merge on `category_id`
(`validate="many_to_one"`); the row count did not change and no record is without a category name.
There are 14,699 unique videos and 438 channels.

## Main results
- Records with 1,000,000+ views and more than 50,000 likes: 6,718.
- Records in Music or Gaming with views above the overall median (318,389): 9,126.
- Entertainment has the most records (12,270, 26.7%), then Music (10,310, 22.4%). Music has the
  highest average views (about 3.19 million).
- Average views by country: GB about 1.58 million, US 1.01 million, IN 0.95 million.
- The channel with the most trending videos is UltimateUnboxing65 (524).

The written explanations of every Task are in the Markdown cells of the notebook.

Author: Samuvel A
