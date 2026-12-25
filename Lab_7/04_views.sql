BEGIN;

CREATE OR REPLACE VIEW public.v_product_catalog AS
SELECT
    p.product_id,
    p.article,
    p.product_name,
    p.product_price,
    p.stock,
    p.attributes,
    c.category_name,
    u.user_name AS seller_name,
    s.inn AS seller_inn
FROM public.products AS p
LEFT JOIN public.category AS c
    ON c.category_id = p.category_id
INNER JOIN public.seller AS s
    ON s.seller_id = p.seller_id
INNER JOIN public.users AS u
    ON u.user_id = s.user_id;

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

CREATE OR REPLACE VIEW public.v_order_summary AS
SELECT
    o.order_id,
    o.order_number,
    o.order_time,
    o.is_paid,
    o.finish_price,
    u.user_name AS customer_name,
    d.tracking_number,
    d.delivery_date,
    a.city AS delivery_city
FROM public.orders AS o
INNER JOIN public.users AS u
    ON u.user_id = o.user_id
LEFT JOIN public.delivery AS d
    ON d.order_id = o.order_id
LEFT JOIN public.address AS a
    ON a.address_id = d.address_id;

COMMIT;