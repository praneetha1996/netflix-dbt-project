import duckdb


con = duckdb.connect("netflix.duckdb")

con.sql("""
    create or replace table raw_netflix_titles as
    select *
    from read_csv_auto('data/netflix_titles.csv', header=true)
""")

rows_loaded = con.sql("select count(*) from raw_netflix_titles").fetchone()[0]
print(f"rows_loaded={rows_loaded}")

preview = con.sql("""
    select show_id, type, title, country, release_year
    from raw_netflix_titles
    limit 5
""").fetchdf()

print(preview.to_string(index=False))

con.close()
