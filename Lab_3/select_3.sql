SELECT
    c.category_id,
    c.category_name,
    COUNT(p.product_id) AS products_count,
    ROUND(AVG(p.product_price), 2) AS avg_price
FROM public.category AS c
LEFT JOIN public.products AS p
    ON p.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_id;