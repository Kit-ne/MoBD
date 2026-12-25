SELECT
    product_id,
    product_name,
    category_id,
    product_price
FROM public.products
WHERE product_price BETWEEN 5000 AND 15000
  AND category_id IN (5, 7, 9);