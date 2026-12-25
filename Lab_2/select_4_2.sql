SELECT
    product_id,
    product_name,
    article,
    product_price
FROM public.products
WHERE product_name ILIKE 'товар #10%';