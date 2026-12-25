BEGIN;

-- B-tree для фильтра по категории и цене
CREATE INDEX IF NOT EXISTS idx_products_cat_price
    ON public.products (category_id, product_price);

-- B-tree для только оплаченных заказов
CREATE INDEX IF NOT EXISTS idx_orders_paid_time
    ON public.orders (order_time)
    INCLUDE (order_id, order_number, finish_price)
    WHERE is_paid = TRUE;

-- B-tree на внешний ключ order_id
CREATE INDEX IF NOT EXISTS idx_product_in_order_order_id
    ON public.product_in_order (order_id);

-- GIN-индекс для поиска по JSONB
CREATE INDEX IF NOT EXISTS idx_products_attributes_gin
    ON public.products USING GIN (attributes);

COMMIT;

-- Обновляем статистику
ANALYZE public.products;
ANALYZE public.orders;
ANALYZE public.product_in_order;