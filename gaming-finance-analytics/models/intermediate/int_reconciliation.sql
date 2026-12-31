{{ config(materialized='table') }}

WITH warehouse AS (

    SELECT
        transaction_id,
        currency,
        amount
    FROM {{ ref('stg_transactions') }}
    WHERE status = 'completed'

),

payment_platform AS (

    SELECT
        transaction_id,
        currency,
        gross_amount
    FROM {{ ref('stg_settlements') }}

)

SELECT
    COALESCE(p.transaction_id, w.transaction_id)
        AS transaction_id,

    p.currency AS source_currency,
    w.currency AS warehouse_currency,

    p.gross_amount AS source_amount,
    w.amount AS warehouse_amount,

    CASE
        WHEN p.transaction_id IS NOT NULL
            AND w.transaction_id IS NOT NULL
            AND p.currency != w.currency
        THEN NULL
        ELSE COALESCE(p.gross_amount, 0)
            - COALESCE(w.amount, 0)
    END AS difference,

    CASE
        WHEN p.transaction_id IS NULL
            THEN 'MISSING_IN_SOURCE'

        WHEN w.transaction_id IS NULL
            THEN 'MISSING_IN_WAREHOUSE'

        WHEN p.currency != w.currency
            THEN 'CURRENCY_MISMATCH'

        WHEN p.gross_amount = w.amount
            THEN 'MATCHED'

        ELSE 'AMOUNT_MISMATCH'
    END AS status

FROM payment_platform p

FULL OUTER JOIN warehouse w
    ON p.transaction_id = w.transaction_id