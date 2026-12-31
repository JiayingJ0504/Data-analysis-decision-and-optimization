SELECT transaction_id
FROM {{ ref('int_transactions_converted') }}

EXCEPT DISTINCT

SELECT transaction_id
FROM {{ ref('fct_transactions') }}