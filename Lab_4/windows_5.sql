WITH daily_revenue AS (
    SELECT
        o.order_time::date AS day,
        SUM(pio.amount * pio.order_price) AS day_revenue
    FROM public.orders AS o
    INNER JOIN public.product_in_order AS pio
        ON pio.order_id = o.order_id
    WHERE o.is_paid = TRUE
    GROUP BY o.order_time::date
)
SELECT
    day,
    day_revenue,
    LAG(day_revenue) OVER w AS prev_day_revenue,
    LEAD(day_revenue) OVER w AS next_day_revenue,
    day_revenue - LAG(day_revenue) OVER w AS diff_from_prev,
    ROUND(
        (day_revenue - LAG(day_revenue) OVER w) * 100.0
        / NULLIF(LAG(day_revenue) OVER w, 0),
        2
    ) AS growth_pct
FROM daily_revenue
WINDOW w AS (ORDER BY day)
ORDER BY day;