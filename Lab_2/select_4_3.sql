SELECT
    delivery_id,
    order_id,
    tracking_number,
    delivery_date
FROM public.delivery
WHERE tracking_number IS NULL;