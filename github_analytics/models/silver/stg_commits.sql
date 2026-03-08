-- models / silver / stg_commits . sql
{{ config (
materialized = 'view'
) }}
with source as (
select * from {{ source ( 'bronze' , 'raw_commits') }}
) ,
cleaned as (
select
  sha as commit_sha,
  repo_full_name as repo_id,
  COALESCE(author_login, 'No Author') AS author_login,
  CAST(author_date AS TIMESTAMP) AS author_date,
  CAST(committer_date  AS TIMESTAMP) AS committer_date,
  EXTRACT(DOW FROM author_date) AS day_of_week,
  EXTRACT(HOUR FROM author_date) AS hour_of_day, 
  SUBSTRING(message FROM 1 FOR 200) AS message
from source
where sha IS NOT NULL
)
select * from cleaned
