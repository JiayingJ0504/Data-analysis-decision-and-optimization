SELECT
    revenue_month,
    game_id,
    COUNT(*) AS row_count

FROM {{ ref('mart_monthly_revenue') }}

GROUP BY revenue_month, game_id

HAVING COUNT(*) > 1