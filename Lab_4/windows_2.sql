WITH ranked_products AS (
    SELECT
        c.category_name,
        p.product_id,
        p.product_name,
        p.product_price,
        ROW_NUMBER() OVER (
            PARTITION BY p.category_id
            ORDER BY p.product_price DESC, p.product_id ASC
        ) AS rn
    FROM public.products AS p
    INNER JOIN public.category AS c
        ON c.category_id = p.category_id
)
SELECT
    category_name,
    product_id,
    product_name,
    product_price,
    rn
FROM ranked_products
WHERE rn <= 3
ORDER BY category_name, rn;