select
    content_type,
    count(*) as total_titles,
    min(release_year) as earliest_release_year,
    max(release_year) as latest_release_year,
    count(distinct rating) as distinct_ratings
from {{ ref('stg_netflix_titles') }}
group by content_type
