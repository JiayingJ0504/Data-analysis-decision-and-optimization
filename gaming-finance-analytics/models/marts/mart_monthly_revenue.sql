{{ config(materialized='table') }}

WITH transactions AS (

    SELECT
        DATE_TRUNC(transaction_date, MONTH) AS revenue_month,
        game_id,
        amount_usd AS gross_revenue_usd,
        NUMERIC '0' AS refund_usd,
        1 AS transaction_count,
        0 AS refund_count

    FROM {{ ref('fct_transactions') }}

    WHERE status = 'completed'

),

refunds AS (

    SELECT
        DATE_TRUNC(refund_date, MONTH) AS revenue_month,
        game_id,
        NUMERIC '0' AS gross_revenue_usd,
        refund_amount_usd AS refund_usd,
        0 AS transaction_count,
        1 AS refund_count

    FROM {{ ref('fct_refunds') }}

),

combined AS (

    SELECT * FROM transactions

    UNION ALL

    SELECT * FROM refunds

)

SELECT
    revenue_month,
    game_id,
    SUM(gross_revenue_usd) AS gross_revenue_usd,
    SUM(refund_usd) AS total_refunds_usd,

    SUM(gross_revenue_usd) - SUM(refund_usd)
        AS net_revenue_usd,

    SUM(transaction_count) AS transaction_count,
    SUM(refund_count) AS refund_count

FROM combined

GROUP BY revenue_month, game_id