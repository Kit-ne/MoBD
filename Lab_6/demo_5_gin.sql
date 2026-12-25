-- Шаг 1
DROP INDEX IF EXISTS public.idx_products_attributes_gin;

EXPLAIN (ANALYZE, BUFFERS)
SELECT product_id, product_name, product_price, attributes
FROM public.products
WHERE attributes @> '{"brand": "Samsung", "storage_gb": 256}'::jsonb;

-- Шаг 2
-- (ожидается Bitmap Index Scan on idx_products_attributes_gin)
CREATE INDEX idx_products_attributes_gin
    ON public.products USING GIN (attributes);

ANALYZE public.products;

EXPLAIN (ANALYZE, BUFFERS)
SELECT product_id, product_name, product_price, attributes
FROM public.products
WHERE attributes @> '{"brand": "Samsung", "storage_gb": 256}'::jsonb;