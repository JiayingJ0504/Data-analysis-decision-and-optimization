SELECT *

FROM {{ ref('mart_monthly_revenue') }}

WHERE net_revenue_usd IS NULL
   OR gross_revenue_usd IS NULL
   OR total_refunds_usd IS NULL

   OR net_revenue_usd != (
       gross_revenue_usd - total_refunds_usd
   )