-- Товары по категории и цене
EXPLAIN (ANALYZE, BUFFERS)
SELECT product_id, product_name, product_price
FROM public.products
WHERE category_id = 5
  AND product_price BETWEEN 10000 AND 12000;

-- Оплачены за 30д
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, order_number, order_time, finish_price
FROM public.orders
WHERE is_paid = TRUE
  AND order_time >= now() - interval '30 days';

-- все позиции заказа
EXPLAIN (ANALYZE, BUFFERS)
SELECT pio.order_id, pio.product_id, p.product_name, pio.amount, pio.order_price
FROM public.product_in_order AS pio
INNER JOIN public.products AS p
    ON p.product_id = pio.product_id
WHERE pio.order_id = 10;