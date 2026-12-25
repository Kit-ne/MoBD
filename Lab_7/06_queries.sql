SELECT u.user_id, u.user_name, u.user_email
FROM public.users AS u
LEFT JOIN public.orders AS o ON o.user_id = u.user_id
WHERE o.order_id IS NULL
ORDER BY u.user_id;

SELECT
    s.seller_id,
    u.user_name AS seller_name,
    SUM(pio.amount) AS total_units_sold,
    SUM(pio.amount * pio.order_price) AS total_revenue
FROM public.seller AS s
INNER JOIN public.users AS u ON u.user_id = s.user_id
INNER JOIN public.products AS p ON p.seller_id = s.seller_id
INNER JOIN public.product_in_order AS pio ON pio.product_id = p.product_id
INNER JOIN public.orders AS o ON o.order_id = pio.order_id
WHERE o.is_paid = TRUE
GROUP BY s.seller_id, u.user_name
HAVING SUM(pio.amount * pio.order_price) > 80000000
ORDER BY total_revenue DESC;

SELECT product_id, product_name, product_price
FROM public.products
WHERE product_price > (SELECT AVG(product_price) FROM public.products)
ORDER BY product_price DESC
LIMIT 10;

WITH RECURSIVE category_tree AS (
    SELECT category_id, category_name, parent_id, 0 AS level, category_name AS full_path
    FROM public.category
    WHERE parent_id IS NULL
    UNION ALL
    SELECT c.category_id, c.category_name, c.parent_id, ct.level + 1, ct.full_path || ' -> ' || c.category_name
    FROM public.category AS c
    INNER JOIN category_tree AS ct ON c.parent_id = ct.category_id
)
SELECT category_id, category_name, level, full_path
FROM category_tree
ORDER BY full_path;

WITH ranked_products AS (
    SELECT
        c.category_name,
        p.product_name,
        p.product_price,
        ROW_NUMBER() OVER (PARTITION BY p.category_id ORDER BY p.product_price DESC, p.product_id) AS rn
    FROM public.products AS p
    INNER JOIN public.category AS c ON c.category_id = p.category_id
)
SELECT category_name, product_name, product_price, rn
FROM ranked_products
WHERE rn <= 3
ORDER BY category_name, rn;

WITH daily_revenue AS (
    SELECT
        o.order_time::date AS day,
        SUM(pio.amount * pio.order_price) AS day_revenue
    FROM public.orders AS o
    INNER JOIN public.product_in_order AS pio ON pio.order_id = o.order_id
    WHERE o.is_paid = TRUE
    GROUP BY o.order_time::date
)
SELECT
    day,
    day_revenue,
    SUM(day_revenue) OVER (ORDER BY day ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total,
    day_revenue - LAG(day_revenue) OVER (ORDER BY day) AS diff_from_prev
FROM daily_revenue
ORDER BY day
LIMIT 15;

SELECT
    product_id,
    product_name,
    product_price,
    attributes ->> 'brand' AS brand,
    (attributes ->> 'storage_gb')::integer AS storage_gb
FROM public.products
WHERE attributes @> '{"brand": "Samsung", "storage_gb": 256}'::jsonb
ORDER BY product_price;

SELECT * FROM public.v_product_catalog WHERE category_name = 'Смартфоны' ORDER BY product_price LIMIT 10;
SELECT * FROM public.v_seller_sales_report ORDER BY total_revenue DESC;
SELECT * FROM public.v_order_summary WHERE is_paid = TRUE ORDER BY order_time DESC LIMIT 10;

EXPLAIN (ANALYZE, BUFFERS)
SELECT product_id, product_name, product_price
FROM public.products
WHERE category_id = 5 AND product_price BETWEEN 10000 AND 12000;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, order_number, order_time, finish_price
FROM public.orders
WHERE is_paid = TRUE AND order_time >= now() - interval '30 days';

EXPLAIN (ANALYZE, BUFFERS)
SELECT pio.order_id, pio.product_id, p.product_name, pio.amount, pio.order_price
FROM public.product_in_order AS pio
INNER JOIN public.products AS p ON p.product_id = pio.product_id
WHERE pio.order_id = 10;

EXPLAIN (ANALYZE, BUFFERS)
SELECT product_id, product_name, product_price, attributes
FROM public.products
WHERE attributes @> '{"brand": "Samsung", "storage_gb": 256}'::jsonb;