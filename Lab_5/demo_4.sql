-- Цена товара ДО изменения
SELECT product_id, product_name, product_price
FROM public.products
WHERE product_id = 1;

-- Меняем цену
UPDATE public.products
SET product_price = product_price + 500
WHERE product_id = 1;

-- Проверяем триггер
SELECT *
FROM public.price_audit_log
ORDER BY log_id DESC;