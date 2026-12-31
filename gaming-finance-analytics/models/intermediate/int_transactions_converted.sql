{{ config(materialized='view') }}

SELECT
    t.*,
    e.usd_rate,
    t.amount * e.usd_rate AS amount_usd,

    CASE
        WHEN e.usd_rate IS NULL THEN 'MISSING_FX_RATE'
        ELSE 'VALID'
    END AS fx_status

FROM {{ ref('stg_transactions') }} t

LEFT JOIN {{ ref('stg_exchange_rates') }} e
    ON t.currency = e.currency
    AND t.transaction_date = e.rate_date