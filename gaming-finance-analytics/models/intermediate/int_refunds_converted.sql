{{ config(materialized='view') }}

SELECT
    r.refund_id,
    r.transaction_id,
    t.game_id,
    t.platform,
    r.refund_date,
    r.currency,
    r.refund_amount,
    e.usd_rate,
    r.refund_amount * e.usd_rate AS refund_amount_usd,

    CASE
        WHEN t.transaction_id IS NULL
            THEN 'MISSING_TRANSACTION'
        WHEN e.usd_rate IS NULL
            THEN 'MISSING_FX_RATE'
        ELSE 'VALID'
    END AS data_quality_status

FROM {{ ref('stg_refunds') }} r

LEFT JOIN {{ ref('stg_transactions') }} t
    ON r.transaction_id = t.transaction_id

LEFT JOIN {{ ref('stg_exchange_rates') }} e
    ON r.currency = e.currency
    AND r.refund_date = e.rate_date