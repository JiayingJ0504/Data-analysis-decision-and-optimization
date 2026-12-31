{{ config(materialized='view') }}

with source_data as (

    select
        transaction_id,
        player_id,
        game_id,
        platform,
        transaction_date,
        UPPER(TRIM(currency)) AS currency,
        CAST(amount AS NUMERIC) AS amount,
        LOWER(TRIM(status)) AS status,
        updated_at,
        ingested_at

    from {{ source('finance_raw', 'transactions') }}
)

select *
from source_data
qualify row_number() over (partition by transaction_id order by updated_at desc, ingested_at desc) = 1