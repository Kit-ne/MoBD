CREATE OR REPLACE VIEW public.v_seller_sales_report AS
SELECT
    s.seller_id,
    u.user_name AS seller_name,
    s.inn,
    COUNT(DISTINCT o.order_id) AS orders_count,
    COALESCE(SUM(pio.amount), 0) AS total_units_sold,
    COALESCE(SUM(pio.amount * pio.order_price), 0) AS total_revenue
FROM public.seller AS s
INNER JOIN public.users AS u
    ON u.user_id = s.user_id
LEFT JOIN public.products AS p
    ON p.seller_id = s.seller_id
LEFT JOIN public.product_in_order AS pio
    ON pio.product_id = p.product_id
LEFT JOIN public.orders AS o
    ON o.order_id = pio.order_id
   AND o.is_paid = TRUE
GROUP BY s.seller_id, u.user_name, s.inn;

-- Демонстрация обращения:
SELECT *
FROM public.v_seller_sales_report
ORDER BY total_revenue DESC;