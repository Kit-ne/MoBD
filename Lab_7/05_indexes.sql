BEGIN;

CREATE INDEX IF NOT EXISTS idx_products_cat_price
    ON public.products (category_id, product_price);

CREATE INDEX IF NOT EXISTS idx_orders_paid_time
    ON public.orders (order_time)
    INCLUDE (order_id, order_number, finish_price)
    WHERE is_paid = TRUE;

CREATE INDEX IF NOT EXISTS idx_product_in_order_order_id
    ON public.product_in_order (order_id);

CREATE INDEX IF NOT EXISTS idx_products_attributes_gin
    ON public.products USING GIN (attributes);

COMMIT;

ANALYZE public.products;
ANALYZE public.orders;
ANALYZE public.product_in_order;