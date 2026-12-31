-- Guard the one-to-one assumption in the reconciliation join.
select transaction_id
from {{ ref('stg_settlements') }}
group by transaction_id
having count(*) > 1 or transaction_id is null
