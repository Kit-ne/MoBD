SELECT
    s.seller_id,
    u.user_name AS seller_name,
    s.inn,
    SUM(pio.amount) AS total_units_sold,
    SUM(pio.amount * pio.order_price) AS total_revenue
FROM public.seller AS s
INNER JOIN public.users AS u
    ON u.user_id = s.user_id
INNER JOIN public.products AS p
    ON p.seller_id = s.seller_id
INNER JOIN public.product_in_order AS pio
    ON pio.product_id = p.product_id
INNER JOIN public.orders AS o
    ON o.order_id = pio.order_id
WHERE o.is_paid = TRUE
GROUP BY s.seller_id, u.user_name, s.inn
HAVING SUM(pio.amount * pio.order_price) > 80000000
ORDER BY total_revenue DESC;