{% set backfill_start = var('backfill_start', none) %}
{% set backfill_end = var('backfill_end', none) %}


{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='transaction_id',
    partition_by={
        "field": "transaction_date",
        "data_type": "date",
        "granularity": "day"
    },
    cluster_by=["game_id", "platform"],
    partition_expiration_days=3650
)
}}

with source_data as(

    select *
    from {{ ref('int_transactions_converted') }}
    {% if is_incremental() %}

    {% if backfill_start is not none
          and backfill_end is not none %}

        WHERE transaction_date >= DATE('{{ backfill_start }}')
          AND transaction_date < DATE('{{ backfill_end }}')

    {% elif backfill_start is not none
            or backfill_end is not none %}

        {{ exceptions.raise_compiler_error(
            'Both backfill dates must be provided'
        ) }}

    {% else %}

        WHERE ingested_at >= (
            SELECT TIMESTAMP_SUB(
                COALESCE(
                    MAX(ingested_at),
                    TIMESTAMP('1970-01-01')
                ),
                INTERVAL 3 DAY
            )
            FROM {{ this }}
        )

    {% endif %}

{% endif %}
)

select s.*
from source_data s

{% if is_incremental() %}
    left join {{ this }} t
    on s.transaction_id = t.transaction_id
    where t.transaction_id is null or s.updated_at > t.updated_at
{% endif %}