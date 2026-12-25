SELECT product_id, product_price, stock FROM public.products WHERE product_id = 2;
SELECT public.place_order(2, 2, 3) AS new_order_id;
SELECT product_id, product_price, stock FROM public.products WHERE product_id = 2;

SELECT public.place_order(2, 2, 999);

SELECT
    s.seller_id,
    u.user_name AS seller_name,
    public.get_seller_revenue(s.seller_id, CURRENT_DATE - 365, CURRENT_DATE) AS revenue_year
FROM public.seller AS s
INNER JOIN public.users AS u ON u.user_id = s.user_id
ORDER BY revenue_year DESC;

UPDATE public.products SET product_price = product_price + 500 WHERE product_id = 1;
SELECT * FROM public.price_audit_log ORDER BY log_id DESC;

SELECT order_id, finish_price FROM public.orders WHERE order_id = 1;

UPDATE public.product_in_order
SET amount = amount + 2
WHERE product_in_order_id = (
    SELECT MIN(product_in_order_id)
    FROM public.product_in_order
    WHERE order_id = 1
);

SELECT order_id, finish_price FROM public.orders WHERE order_id = 1;