SELECT
    product_id,
    product_name,
    category_id,
    product_price
FROM public.products
WHERE (category_id = 5 OR category_id = 6)
  AND product_price < 20000;