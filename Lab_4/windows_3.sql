SELECT
    o.order_time::date AS day,
    SUM(pio.amount * pio.order_price) AS day_revenue,
    SUM(SUM(pio.amount * pio.order_price)) OVER (
        ORDER BY o.order_time::date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM public.orders AS o
INNER JOIN public.product_in_order AS pio
    ON pio.order_id = o.order_id
WHERE o.is_paid = TRUE
GROUP BY o.order_time::date
ORDER BY day;