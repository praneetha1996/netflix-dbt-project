with title_genres as (
    select
        show_id,
        content_type,
        release_year,
        trim(genre) as genre
    from {{ ref('stg_netflix_titles') }},
    unnest(string_split(listed_in, ',')) as genres(genre)
)

select
    genre,
    count(distinct show_id) as total_titles,
    count(distinct case when content_type = 'Movie' then show_id end) as movie_count,
    count(distinct case when content_type = 'TV Show' then show_id end) as tv_show_count,
    min(release_year) as earliest_release_year,
    max(release_year) as latest_release_year
from title_genres
where genre is not null
  and genre <> ''
group by genre
