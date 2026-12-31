{{ config( materialized='view') }}

select 
        refund_id,
        transaction_id,
        refund_date,
        UPPER(TRIM(currency)) AS currency,
        CAST(refund_amount AS NUMERIC) AS refund_amount,
from {{ source('finance_raw', 'refunds') }}