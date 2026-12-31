{{ config(
    materialized='table',
    partition_by={
        "field": "refund_date",
        "data_type": "date",
        "granularity": "day"
    },
    cluster_by=["game_id", "platform"],
    partition_expiration_days=3650
) }}

SELECT
    refund_id,
    transaction_id,
    game_id,
    platform,
    refund_date,
    currency,
    refund_amount,
    usd_rate,
    refund_amount_usd,
    data_quality_status

FROM {{ ref('int_refunds_converted') }}