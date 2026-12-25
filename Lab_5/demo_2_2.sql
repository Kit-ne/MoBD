-- Шаг 1: (ошибка)
SELECT public.place_order(2, 2, 999);

-- Шаг 2: (проверяем, изменился ли остаток и есть ли заказ)
SELECT product_id, product_name, stock
FROM public.products
WHERE product_id = 2;

SELECT order_id, order_number, finish_price, user_id
FROM public.orders
WHERE user_id = 2
ORDER BY order_id DESC
LIMIT 3;