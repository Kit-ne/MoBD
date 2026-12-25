SELECT product_id, product_name, product_price, stock
FROM public.products
WHERE product_id = 1;

-- 2. Выполняем связанные изменения в транзакции
BEGIN;

INSERT INTO public.orders (order_number, is_paid, order_time, finish_price, user_id)
VALUES ('ORD-TX-OK-1', TRUE, now(), 1, 1);

INSERT INTO public.product_in_order (order_id, product_id, amount, order_price)
SELECT
    currval(pg_get_serial_sequence('public.orders', 'order_id')),
    product_id,
    2,
    product_price
FROM public.products
WHERE product_id = 1;

UPDATE public.products
SET stock = stock - 2
WHERE product_id = 1;

COMMIT;

-- 3. Проверяем ПОСЛЕ COMMIT: заказ создан
SELECT order_id, order_number, finish_price, user_id
FROM public.orders
WHERE order_number = 'ORD-TX-OK-1';

SELECT product_id, product_name, stock
FROM public.products
WHERE product_id = 1;