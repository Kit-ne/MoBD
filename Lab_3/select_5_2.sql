SELECT
    product_id,
    product_name,
    category_id,
    product_price
FROM public.products
WHERE category_id IN (
    SELECT category_id
    FROM public.category
    WHERE parent_id = 1
)
ORDER BY category_id, product_id;