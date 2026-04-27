select
    rating,
    count(*) as total_titles,
    sum(case when content_type = 'Movie' then 1 else 0 end) as movie_count,
    sum(case when content_type = 'TV Show' then 1 else 0 end) as tv_show_count,
    round(avg(release_year), 1) as avg_release_year
from {{ ref('stg_netflix_titles') }}
group by rating
