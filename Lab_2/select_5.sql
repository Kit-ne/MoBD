SELECT
    product_id,
    product_name,
    category_id,
    product_price
FROM public.products
ORDER BY category_id ASC, product_price DESC;