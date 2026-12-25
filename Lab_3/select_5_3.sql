SELECT
    u.user_id,
    u.user_name,
    u.user_email
FROM public.users AS u
WHERE EXISTS (
    SELECT 1
    FROM public.orders AS o
    WHERE o.user_id = u.user_id
      AND o.is_paid = TRUE
)
ORDER BY u.user_id;