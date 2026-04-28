with source as (
    select *
    from {{ source('netflix_raw', 'raw_netflix_titles') }}
),

cleaned as (
    select
        trim(show_id) as show_id,
        trim(type) as content_type,
        trim(title) as title,
        nullif(trim(director), '') as director,
        nullif(trim("cast"), '') as cast_members,
        coalesce(nullif(trim(country), ''), 'Unknown') as country,
        cast(try_strptime(trim(date_added), '%B %d, %Y') as date) as date_added,
        cast(release_year as integer) as release_year,
        coalesce(
            nullif(
                case
                    when coalesce(regexp_extract(trim(rating), '^[0-9]+ min$'), '') <> '' then null
                    else trim(rating)
                end,
                ''
            ),
            'Unrated'
        ) as rating,
        coalesce(
            nullif(trim(duration), ''),
            case
                when coalesce(regexp_extract(trim(rating), '^[0-9]+ min$'), '') <> '' then trim(rating)
            end
        ) as duration,
        cast(regexp_extract(
            coalesce(
                nullif(trim(duration), ''),
                case
                    when coalesce(regexp_extract(trim(rating), '^[0-9]+ min$'), '') <> '' then trim(rating)
                end
            ),
            '^[0-9]+'
        ) as integer) as duration_number,
        trim(regexp_replace(
            coalesce(
                nullif(trim(duration), ''),
                case
                    when coalesce(regexp_extract(trim(rating), '^[0-9]+ min$'), '') <> '' then trim(rating)
                end
            ),
            '^[0-9]+',
            ''
        )) as duration_unit,
        trim(listed_in) as listed_in,
        trim(description) as description
    from source
)

select *
from cleaned
