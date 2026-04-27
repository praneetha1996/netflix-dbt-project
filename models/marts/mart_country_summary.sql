select
    country,
    count(*) as total_titles,
    sum(case when content_type = 'Movie' then 1 else 0 end) as movie_count,
    sum(case when content_type = 'TV Show' then 1 else 0 end) as tv_show_count,
    min(release_year) as earliest_release_year,
    max(release_year) as latest_release_year
from {{ ref('stg_netflix_titles') }}
group by country
