# Part 1: Python Foundations and Data Structures

This notebook loads the TrendPulse trending-video files once and then does all the work in core Python:
functions, `try/except`, loops, conditions and the right data structure for each job. Pandas is used
only for `pd.read_csv()` and `df.to_dict("records")`.

## Data source
The files follow the schema of the public *Trending YouTube Video Statistics* dataset (Kaggle).
The files used here are **synthetic** (made by the programme team with a fixed seed of 42), so the
patterns found are findings about this dataset, not facts about real YouTube.

Files used (in `data/`): `USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, `categories.csv`.
No file was trimmed.

## How to install and run
1. Install the dependency: `pip install -r requirements.txt`.
2. Open `part1_python_foundations.ipynb` in Google Colab.
3. The first cell clones this repository and moves into this folder, so the `data/` folder is found.
   If you run the notebook locally, put the 4 CSV files in `data/` next to the notebook and skip that cell.
4. Run Runtime > Restart and run all. The notebook runs top to bottom with no errors.

## Settings
Countries: US, GB, IN. Minimum rows: 40,000. Seed: 42. All settings are variables at the top of the
notebook, and a run header is printed with f-strings.

## Loaded records
US 16,080, GB 15,075, IN 15,075. Total 46,230 (above the 40,000 required).

## Cleaning rules
- `views`, `likes`, `dislikes`, `comment_count` become integers. A blank or bad value becomes `None`
  (unknown). It is not replaced by 0, because 0 would wrongly mean "nobody liked it". No record is dropped.
- `comments_disabled`, `ratings_disabled`, `video_error_or_removed` become True/False.
- `trending_date` is stored as year.day.month (for example `17.14.11` is 14 November 2017) and is parsed
  with `%y.%d.%m`. `publish_time` is parsed with `%Y-%m-%dT%H:%M:%S.%fZ`.
- Every conversion uses `try/except`, so one bad value never stops the notebook.

Parse failures: likes 12 and comment_count 36 (blank values). All other fields: 0.

## Classification (`classify_video`)
Edge cases are checked first, so there is never a division by zero: blank views, ratings disabled, blank
likes or dislikes, and likes + dislikes = 0 all give **Unrated**. Then, with like ratio =
likes / (likes + dislikes):

| Label | Rule |
|---|---|
| Divisive | like ratio below 0.70 |
| Viral Hit | at least 1,000,000 views and like ratio at least 0.90 |
| Low Engagement | fewer than 50,000 views |
| Steady Performer | everything else |

Counts: Steady Performer 32,490, Viral Hit 8,864, Low Engagement 3,480, Divisive 840, Unrated 556
(46,230 in total).

## Design decisions
- A list of dictionaries holds the cleaned records, tuples hold fixed key values, sets compare video IDs
  between countries, a `Counter` counts channel appearances, and a nested dictionary holds
  country -> category -> count.
- The repeated "convert a field, check for `None`, count the failure" block is one function,
  `convert_field`.
- The explanations of every Task are in the Markdown cells of the notebook.

Author: Samuvel A
