-- Шаг 1:
BEGIN;

INSERT INTO public.orders (order_number, is_paid, order_time, finish_price, user_id)
VALUES ('ORD-TX-FAIL-1', FALSE, now(), 1, 1);

INSERT INTO public.product_in_order (order_id, product_id, amount, order_price)
SELECT
    currval(pg_get_serial_sequence('public.orders', 'order_id')),
    product_id,
    500,
    product_price
FROM public.products
WHERE product_id = 1;

UPDATE public.products
SET stock = stock - 500
WHERE product_id = 1;

-- Шаг 2:
ROLLBACK;

-- Заказа нет (0 строк), остаток товара не изменился
SELECT *
FROM public.orders
WHERE order_number = 'ORD-TX-FAIL-1';

SELECT product_id, product_name, stock
FROM public.products
WHERE product_id = 1;