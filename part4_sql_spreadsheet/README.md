# Part 4: SQL (and what was not done)

## Tools
SQLite, used through Python's `sqlite3` in Google Colab, instead of MySQL Workbench. The SQL is
standard (CREATE TABLE with primary and foreign keys, joins, GROUP BY, HAVING), so it also runs in MySQL
with small changes. Pandas is used to prepare the CSV tables.

## Data source
The data follows the schema of the public Trending YouTube Video Statistics dataset (Kaggle). The files
used are **synthetic** (made by the programme team).

## How the tables were prepared (Pandas)
The three country files were combined with a `country` column and dates were parsed. Cleaning: 230
duplicates (same video, date, country) and 92 records of removed or errored videos were dropped, and the
few blank `likes` and `comment_count` values were filled with the median (45,908 rows left). Three tables
were saved with `to_csv(index=False)` in `data/`: `categories` (17 rows, from `categories.csv`),
`videos` (14,688 rows, one per unique video, made with `drop_duplicates("video_id")`; every video has
only one category) and `trending_records` (45,908 rows, one per video per day per country, with a new
`record_id`). Dates are stored as ISO text.

## How to run
1. `pip install -r requirements.txt`
2. Open `part4_sql_spreadsheet.ipynb` in Google Colab (the first cell clones this repository).
3. Run Runtime > Restart and run all. `schema.sql` drops and recreates the database from scratch, the CSV
   files in `data/` are loaded, and the queries run. RIGHT JOIN needs SQLite 3.39 or newer (3.45.1 was used).

## Schema design decisions
Three tables: `categories` (PK `category_id`), `videos` (PK `video_id`, FK `category_id`) and
`trending_records` (PK `record_id`, FK `video_id`). A video appears once in `videos`, but many times in
`trending_records` (one row per day per country), so title, channel and category are not repeated 45,908
times. Foreign keys are switched on (`PRAGMA foreign_keys = ON`) and `PRAGMA foreign_key_check` found 0
violations. Row counts after loading (`SELECT COUNT(*)`): categories 17, videos 14,688,
trending_records 45,908.

## Not attempted
The spreadsheet workbook (Tasks 7 and 8: pivot table, XLOOKUP, COUNTIF/SUM/AVERAGE, conditional
formatting, named range) was not built. The cross-check was therefore done between SQL and Pandas instead
of SQL and a spreadsheet.

## Cross-check (SQL against Pandas)
- US record count: SQL 15968, Pandas 15968, agree: True
- Average views of the Music category: SQL 3193066.33, Pandas 3193066.33, agree: True

## Queries and output

### Query 1: the 10 most viewed trending records in the US (SELECT, WHERE, ORDER BY, LIMIT, alias)

```sql
SELECT video_id, trending_date, views AS record_views
FROM trending_records
WHERE country = 'US'
ORDER BY views DESC
LIMIT 10
```

Output:

```
   video_id trending_date  record_views
HPG-bd_JLxn    2018-01-11     129229245
yd4LMLxXzWE    2018-01-06     119711498
HPG-bd_JLxn    2018-01-10     109129467
Nc1MUQvmyWO    2017-12-18      97553795
yd4LMLxXzWE    2018-01-05      97342335
HPG-bd_JLxn    2018-01-09      90679797
Nc1MUQvmyWO    2017-12-17      83611280
h5eHGd1GiiS    2017-12-11      82623566
yd4LMLxXzWE    2018-01-04      80368655
HPG-bd_JLxn    2018-01-08      70261074
```

### Query 2: the countries present (DISTINCT)

```sql
SELECT DISTINCT country
FROM trending_records
ORDER BY country
```

Output:

```
country
     GB
     IN
     US
```

### Query 3: records and average views per country (GROUP BY)

```sql
SELECT country, COUNT(*) AS records, ROUND(AVG(views)) AS avg_views
FROM trending_records
GROUP BY country
ORDER BY avg_views DESC
```

Output:

```
country  records  avg_views
     GB    14970  1583959.0
     US    15968  1014564.0
     IN    14970   953217.0
```

### Query 4: channels with at least 5 trending videos (GROUP BY, HAVING)

```sql
SELECT channel_title, COUNT(*) AS trending_videos
FROM videos
GROUP BY channel_title
HAVING COUNT(*) >= 5
ORDER BY trending_videos DESC
LIMIT 10
```

Output:

```
        channel_title  trending_videos
   UltimateUnboxing65              522
     QuietChallenge75              466
     OfficialReview41              457
     InsaneReaction46              321
 Brand NewChallenge45              302
     UltimateSpeech20              292
       CrazyTrailer91              283
      WildHighlights7              245
       UltimateVlog96              233
SurprisingChallenge82              216
```

### Query 5: the 5 most viewed records with title and category (three-table INNER JOIN)

**Why this join:** Only a record that has a video and a category is useful for a list with title and category name, and every record has both, so INNER JOIN keeps exactly the complete rows. A LEFT JOIN would give the same rows here but suggests that missing matches are expected.

```sql
SELECT r.country, v.title, c.category_name, r.views
FROM trending_records AS r
INNER JOIN videos AS v ON r.video_id = v.video_id
INNER JOIN categories AS c ON v.category_id = c.category_id
ORDER BY r.views DESC
LIMIT 5
```

Output:

```
country                                            title category_name     views
     GB                      Lena Ortiz - Monsoon (Live)         Music 360760164
     GB The Hollow Pines - Phones (Official Video) WATCH         Music 343297002
     GB                      Lena Ortiz - Monsoon (Live)         Music 286714357
     GB The Hollow Pines - Phones (Official Video) WATCH         Music 282812154
     GB      Rook & Vale - Phones (Official Video) WATCH         Music 255362869
```

### Query 6: categories with average views above 1 million (INNER JOIN, GROUP BY, HAVING)

**Why this join:** The average is calculated over trending records that belong to a category, so only matching rows are needed and INNER JOIN is the right choice.

```sql
SELECT c.category_name, COUNT(*) AS records, ROUND(AVG(r.views)) AS avg_views
FROM trending_records AS r
INNER JOIN videos AS v ON r.video_id = v.video_id
INNER JOIN categories AS c ON v.category_id = c.category_id
GROUP BY c.category_name
HAVING AVG(r.views) > 1000000
ORDER BY avg_views DESC
```

Output:

```
category_name  records  avg_views
        Music    10286  3193066.0
```

### Query 7: categories that have no video in the data (LEFT JOIN)

**Why this join:** The question is about categories that are missing from the videos table. LEFT JOIN keeps every category and puts NULL where no video matches, so `WHERE v.video_id IS NULL` finds them. An INNER JOIN would drop exactly those categories and the answer would always be empty.

```sql
SELECT c.category_id, c.category_name
FROM categories AS c
LEFT JOIN videos AS v ON c.category_id = v.category_id
WHERE v.video_id IS NULL
ORDER BY c.category_id
```

Output:

```
 category_id         category_name
          29 Nonprofits & Activism
          30                Movies
          43                 Shows
```

### Query 8: number of videos per category, including empty categories (RIGHT JOIN)

**Why this join:** The report must list every category, even one with 0 videos, so the categories table (the right table) must keep all its rows, which is what RIGHT JOIN does. `COUNT(v.video_id)` counts only real videos, so empty categories show 0. An INNER JOIN would hide the empty categories.

```sql
SELECT c.category_name, COUNT(v.video_id) AS videos
FROM videos AS v
RIGHT JOIN categories AS c ON v.category_id = c.category_id
GROUP BY c.category_name
ORDER BY videos DESC
```

Output:

```
        category_name  videos
        Entertainment    3385
                Music    1882
      News & Politics    1379
       People & Blogs    1330
               Comedy    1128
     Film & Animation     827
               Sports     797
               Gaming     767
        Howto & Style     742
 Science & Technology     660
            Education     653
     Autos & Vehicles     415
       Pets & Animals     395
      Travel & Events     328
                Shows       0
Nonprofits & Activism       0
               Movies       0
```

Author: Samuvel A
