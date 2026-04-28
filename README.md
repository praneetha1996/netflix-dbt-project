# Netflix dbt Learning Project

This project is a beginner-friendly, end-to-end dbt project using a Netflix catalog dataset and DuckDB as a local database.

The goal is to learn how dbt organizes SQL transformations from raw data into cleaned staging models and final analytics marts.

## Project Flow

```text
Netflix CSV
   -> DuckDB raw table
   -> dbt staging view
   -> dbt mart tables
   -> SQL analysis
```

## Tools Used

- DuckDB: local database stored as a `.duckdb` file
- dbt: SQL transformation framework
- dbt-duckdb: adapter that lets dbt connect to DuckDB
- PowerShell: command line used to run setup commands

## Folder Structure

```text
dbt_project/
  data/
    netflix_titles.csv
  models/
    staging/
      schema.yml
      src_netflix.yml
      stg_netflix_titles.sql
    marts/
      mart_content_type_summary.sql
      mart_country_summary.sql
      mart_genre_summary.sql
      mart_rating_summary.sql
      schema.yml
  tests/
    assert_release_year_not_in_future.sql
  dbt_project.yml
  profiles.yml
  load_csv_to_duckdb.py
  requirements.txt
```

## Data Source

The raw dataset is stored at:

```text
data/netflix_titles.csv
```

It contains Netflix catalog records with columns such as:

- `show_id`
- `type`
- `title`
- `director`
- `cast`
- `country`
- `date_added`
- `release_year`
- `rating`
- `duration`
- `listed_in`
- `description`

## Step 1: Load CSV Into DuckDB

The helper script:

```text
load_csv_to_duckdb.py
```

creates a local DuckDB database file and loads the CSV into a raw table:

```text
netflix.duckdb
raw_netflix_titles
```

Run:

```powershell
python load_csv_to_duckdb.py
```

Expected result:

```text
rows_loaded=8807
```

## Step 2: dbt Project Configuration

`dbt_project.yml` tells dbt:

- the project name
- where model SQL files live
- how staging and mart models should be materialized

In this project:

```text
staging models -> views
mart models    -> tables
```

`profiles.yml` tells dbt how to connect to DuckDB:

```yaml
type: duckdb
path: netflix.duckdb
schema: main
```

## Step 3: Source Definition

The file:

```text
models/staging/src_netflix.yml
```

defines the existing raw table for dbt:

```text
raw_netflix_titles
```

In dbt SQL, we reference it using:

```sql
{{ source('netflix_raw', 'raw_netflix_titles') }}
```

## Step 4: Staging Model

The staging model:

```text
models/staging/stg_netflix_titles.sql
```

cleans and standardizes the raw Netflix data.

Examples of cleanup:

- renames `type` to `content_type`
- renames `cast` to `cast_members`
- replaces missing country values with `Unknown`
- converts `date_added` from text into a date
- splits `duration` into `duration_number` and `duration_unit`
- replaces missing ratings with `Unrated`

This creates:

```text
main.stg_netflix_titles
```

## Step 5: Mart Models

Mart models are final analytics tables.

### Content Type Summary

File:

```text
models/marts/mart_content_type_summary.sql
```

Answers:

```text
How many Movies vs TV Shows are in the Netflix catalog?
```

### Country Summary

File:

```text
models/marts/mart_country_summary.sql
```

Answers:

```text
Which countries have the most Netflix titles?
How many are Movies vs TV Shows?
```

### Rating Summary

File:

```text
models/marts/mart_rating_summary.sql
```

Answers:

```text
Which ratings are most common?
How are ratings split between Movies and TV Shows?
```

### Genre Summary

File:

```text
models/marts/mart_genre_summary.sql
```

Answers:

```text
Which Netflix genres/categories have the most titles?
How are genres split between Movies and TV Shows?
```

## Step 6: Run dbt

Check the dbt project and DuckDB connection:

```powershell
dbt debug --profiles-dir .
```

Build the staging view and mart tables:

```powershell
dbt run --profiles-dir .
```

Run data quality tests:

```powershell
dbt test --profiles-dir .
```

Generate dbt documentation metadata:

```powershell
dbt docs generate --profiles-dir .
```

## Step 7: View Results In DuckDB

Open DuckDB:

```powershell
duckdb netflix.duckdb
```

Show tables:

```sql
show tables;
```

Query the mart tables:

```sql
select * from mart_content_type_summary;
```

```sql
select *
from mart_country_summary
order by total_titles desc
limit 10;
```

```sql
select *
from mart_rating_summary
order by total_titles desc;
```

## What dbt Adds

Without dbt, we could manually run SQL. dbt makes the work organized, repeatable, and easier to maintain.

dbt helps with:

- organizing SQL into model files
- tracking dependencies with `ref()`
- referencing raw tables with `source()`
- building views and tables automatically
- rerunning transformations consistently
- adding tests and documentation later

## Current Model DAG

```text
raw_netflix_titles
   -> stg_netflix_titles
      -> mart_content_type_summary
      -> mart_country_summary
      -> mart_genre_summary
      -> mart_rating_summary
```

## Next Learning Steps

- Add a dashboard or notebook on top of the mart tables
