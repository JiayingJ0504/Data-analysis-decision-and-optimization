{{ config(materialized='table') }}

SELECT
    transaction_id,

    COALESCE(source_currency, warehouse_currency)
        AS currency,

    source_currency,
    warehouse_currency,

    source_amount,
    warehouse_amount,
    difference,

    ABS(difference) AS absolute_difference,

    status AS reconciliation_status,

    CASE
        WHEN status = 'MATCHED' THEN FALSE
        ELSE TRUE
    END AS requires_investigation

FROM {{ ref('int_reconciliation') }}