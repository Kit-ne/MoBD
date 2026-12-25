WITH customer_stats AS (
    SELECT
        o.user_id,
        COUNT(o.order_id) AS paid_orders_count,
        SUM(o.finish_price) AS total_spent
    FROM public.orders AS o
    WHERE o.is_paid = TRUE
    GROUP BY o.user_id
),
avg_stats AS (
    SELECT
        ROUND(AVG(total_spent), 2) AS avg_spent
    FROM customer_stats
)
SELECT
    u.user_id,
    u.user_name,
    cs.paid_orders_count,
    cs.total_spent,
    a.avg_spent
FROM customer_stats AS cs
INNER JOIN public.users AS u
    ON u.user_id = cs.user_id
CROSS JOIN avg_stats AS a
WHERE cs.total_spent > a.avg_spent
ORDER BY cs.total_spent DESC;