WITH seller_category_revenue AS (
    SELECT
        c.category_id,
        c.category_name,
        s.seller_id,
        u.user_name AS seller_name,
        SUM(pio.amount * pio.order_price) AS seller_revenue
    FROM public.orders AS o
    INNER JOIN public.product_in_order AS pio
        ON pio.order_id = o.order_id
    INNER JOIN public.products AS p
        ON p.product_id = pio.product_id
    INNER JOIN public.category AS c
        ON c.category_id = p.category_id
    INNER JOIN public.seller AS s
        ON s.seller_id = p.seller_id
    INNER JOIN public.users AS u
        ON u.user_id = s.user_id
    WHERE o.is_paid = TRUE
    GROUP BY c.category_id, c.category_name, s.seller_id, u.user_name
)
SELECT
    category_name,
    seller_name,
    seller_revenue,
    SUM(seller_revenue) OVER (PARTITION BY category_id) AS category_revenue,
    ROUND(
        seller_revenue * 100.0 / NULLIF(SUM(seller_revenue) OVER (PARTITION BY category_id), 0),
        2
    ) AS share_pct
FROM seller_category_revenue
ORDER BY category_name, share_pct DESC;