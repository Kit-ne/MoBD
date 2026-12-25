-- Проверка суммы заказа
SELECT order_id, order_number, finish_price
FROM public.orders
WHERE order_id = 1;

-- Увеличиваем количество позиции +2
UPDATE public.product_in_order
SET amount = amount + 2
WHERE product_in_order_id = (
    SELECT MIN(product_in_order_id)
    FROM public.product_in_order
    WHERE order_id = 1
)
RETURNING product_in_order_id, order_id, product_id, amount, order_price;
