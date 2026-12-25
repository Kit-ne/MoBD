SELECT
    u.user_id,
    u.user_name,
    u.user_email
FROM public.users AS u
LEFT JOIN public.orders AS o
    ON o.user_id = u.user_id
WHERE o.order_id IS NULL
ORDER BY u.user_id;