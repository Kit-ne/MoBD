-- Проверка товара
SELECT product_id, product_name, product_price, stock
FROM public.products
WHERE product_id = 2;

-- Заказ
SELECT public.place_order(2, 2, 3) AS new_order_id;

SELECT order_id, order_number, finish_price, user_id
FROM public.orders
WHERE user_id = 2
ORDER BY order_id DESC
LIMIT 3;