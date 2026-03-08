-- models/silver/stg_issues.sql


{{ config(
    materialized='view'
) }}


with source as (
    select * from {{ source('bronze','raw_issues') }}
),


cleaned as (
    select
        repo_full_name as repo_id,
        CAST(issue_number AS INTEGER) AS issue_id,
        CAST(created_at AS TIMESTAMP) AS issue_created_at,
        CAST(updated_at AS TIMESTAMP) AS issue_updated_at,
        CAST(closed_at AS TIMESTAMP) AS issue_closed_at,
        CAST(is_pull_request AS BOOLEAN) AS is_pull_request,
        state as issue_state
    from source
    where issue_number is not null
),


with_time as (
    select
        *,
        case
            when issue_updated_at is not null then
                extract(epoch from issue_updated_at - issue_created_at)/3600
            when issue_updated_at is null and issue_closed_at is not null then
                extract(epoch from issue_closed_at - issue_created_at)/3600
            else null
        end as time_to_close_hours
    from cleaned
)


select *
from with_time
where is_pull_request = false


