{{ config(materialized='view') }}

SELECT
    settlement_id,
    transaction_id,
    UPPER(TRIM(currency)) AS currency,
    CAST(gross_amount AS NUMERIC) AS gross_amount,
    CAST(platform_fee AS NUMERIC) AS platform_fee,
    CAST(net_payout AS NUMERIC) AS net_payout,
    settlement_date

FROM {{ source('finance_raw', 'settlements') }}