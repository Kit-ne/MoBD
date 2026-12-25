SELECT
    c.category_name,
    p.product_name,
    p.product_price,
    ROW_NUMBER() OVER w AS rn,
    RANK() OVER w AS rnk,
    DENSE_RANK() OVER w AS dense_rnk
FROM public.products AS p
INNER JOIN public.category AS c
    ON c.category_id = p.category_id
WINDOW w AS (
    PARTITION BY p.category_id
    ORDER BY p.product_price DESC
)
ORDER BY c.category_name, p.product_price DESC, p.product_id;