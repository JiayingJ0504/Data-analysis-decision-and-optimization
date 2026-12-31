{{ config (materialized='view') }}

select
    rate_date,
    UPPER(TRIM(currency)) AS currency,
    cast(usd_rate as numeric) AS usd_rate

from {{ source('finance_raw', 'exchange_rates') }}