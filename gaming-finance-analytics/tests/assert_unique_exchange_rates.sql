SELECT
    rate_date,
    currency,
    COUNT(*) AS row_count

FROM {{ ref('stg_exchange_rates') }}

GROUP BY rate_date, currency

HAVING COUNT(*) > 1