# Part 3: Visualization, EDA and Business Thinking

This notebook profiles the TrendPulse trending-video data, draws five Matplotlib charts, measures
distributions, outliers and correlations, builds a funnel and ends with a content strategy briefing.

## Data source
The files follow the schema of the public *Trending YouTube Video Statistics* dataset (Kaggle). The files
used here are **synthetic** (made by the programme team), so the patterns are findings about this dataset,
not facts about real YouTube. Files (in `data/`): `USvideos.csv`, `GBvideos.csv`, `INvideos.csv`,
`categories.csv`. This Part uses its own copy of the data and its own cleaning steps.

## How to install and run
1. `pip install -r requirements.txt`
2. Open `part3_visualization_eda.ipynb` in Google Colab. The first cell clones this repository and moves
   into this folder so that `data/` is found. Locally, put the 4 CSV files in `data/` and skip that cell.
3. Run Runtime > Restart and run all. Charts are saved in `charts/`.

## What was done
Tasks 1, 2, 4, 5, 6, 7, 10 and 11 are done. Task 3 (Plotly interactive charts), Task 8 (retention) and
Task 9 (cohorts) were **not attempted**.

## Cleaning (Task 1)
46,230 records were combined. 230 duplicates (same video, date and country) and 92 records of removed or
errored videos were dropped, leaving 45,908 rows. Blank `likes` (0.03%) and `comment_count` (0.08%) were
filled with the median. `description` (3.51% blank) is not used. Category names were added with a left
merge, and `days_to_trend` (median 3 days, mean 5.1) was computed.

## Charts (in `charts/`)
a records per category, b histogram of log10 views, c views vs likes (log scales), d average views per
trending day, e box plot of views by category, f correlation heatmap. Each chart has a written
interpretation in the notebook.

## Main findings
- Views and likes (0.92) and views and comment count (0.92) are the two strongest correlations.
- Views and likes are right-skewed (mean above median above mode). About 11% of records are IQR outliers
  for each variable; they are kept because they are the biggest hits.
- Funnel (unique videos):

| Stage | Videos | Conversion | Share of all |
|---|---|---|---|
| All videos that trended | 14,688 | - | 100% |
| Peak views above the median | 7,344 | 50.0% | 50.0% |
| Peak views above the 90th percentile | 1,469 | 20.0% | 10.0% |
| With 1,000+ comments | 1,440 | 98.0% | 9.8% |

## Content strategy briefing
Entertainment (12,244 records) and Music (10,286) together make up about half of all trending records
(49%). Music is the strongest category per video: its median is about 917,000 views against about 355,000
for Entertainment. The median video trends 3 days after it is published, and 75% trend within 6 days.
Views, likes and comments rise together (correlation 0.92), and 98% of the videos in the top 10% by peak
views also have 1,000+ comments. Music is the top category in GB (33.3% of records), while Entertainment
leads in IN (33.9%) and US (27.2%). GB has the highest average views (1.58 million against 1.01 million
in US and 0.95 million in IN), but the medians are similar, so this gap comes from a few very large
videos. What separates videos that stay on the list from those that vanish was not analysed, because
the retention analysis was not attempted. Limitation: the data only contains videos that did trend, and
it is synthetic.

Author: Samuvel A
