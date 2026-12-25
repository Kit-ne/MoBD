SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.product_price,
    ROUND(AVG(p.product_price) OVER (PARTITION BY p.category_id), 2) AS category_avg_price,
    ROUND(p.product_price - AVG(p.product_price) OVER (PARTITION BY p.category_id), 2) AS diff_from_avg
FROM public.products AS p
INNER JOIN public.category AS c
    ON c.category_id = p.category_id
ORDER BY c.category_name, p.product_id;