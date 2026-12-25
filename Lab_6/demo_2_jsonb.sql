-- 2_1
SELECT
    product_id,
    product_name,
    attributes -> 'brand' AS brand_json,
    attributes ->> 'brand' AS brand_text,
    (attributes ->> 'storage_gb')::integer AS storage_gb
FROM public.products
WHERE category_id = 5
ORDER BY product_id
LIMIT 10;

-- 2_2
SELECT
    product_id,
    product_name,
    product_price,
    attributes
FROM public.products
WHERE attributes @> '{"brand": "Samsung", "storage_gb": 256}'::jsonb
ORDER BY product_price;

-- 2_3
SELECT
    product_id,
    product_name,
    category_id,
    attributes ->> 'color' AS color
FROM public.products
WHERE attributes @> '{"color": "black"}'::jsonb
  AND attributes ? 'material'
ORDER BY category_id, product_id
LIMIT 15;