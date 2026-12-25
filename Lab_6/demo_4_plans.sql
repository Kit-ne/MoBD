-- 1 (ожидается Index Scan / Bitmap Index Scan по idx_products_cat_price)
EXPLAIN (ANALYZE, BUFFERS)
SELECT product_id, product_name, product_price
FROM public.products
WHERE category_id = 5
  AND product_price BETWEEN 10000 AND 12000;

-- 2 (ожидается Index Only Scan / Index Scan по idx_orders_paid_time)
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, order_number, order_time, finish_price
FROM public.orders
WHERE is_paid = TRUE
  AND order_time >= now() - interval '30 days';

-- 3 (ожидается Index Scan / Bitmap Index Scan по idx_product_in_order_order_id)
EXPLAIN (ANALYZE, BUFFERS)
SELECT pio.order_id, pio.product_id, p.product_name, pio.amount, pio.order_price
FROM public.product_in_order AS pio
INNER JOIN public.products AS p
    ON p.product_id = pio.product_id
WHERE pio.order_id = 10;