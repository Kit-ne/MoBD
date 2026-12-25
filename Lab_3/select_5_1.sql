SELECT
    product_id,
    product_name,
    product_price
FROM public.products
WHERE product_price > (
    SELECT AVG(product_price)
    FROM public.products
)
ORDER BY product_price DESC;