SELECT
    p.product_id,
    p.product_name,
    p.product_price,
    c.category_name,
    s.seller_id,
    s.inn AS seller_inn,
    u.user_name AS seller_name
FROM public.products AS p
INNER JOIN public.category AS c
    ON c.category_id = p.category_id
INNER JOIN public.seller AS s
    ON s.seller_id = p.seller_id
INNER JOIN public.users AS u
    ON u.user_id = s.user_id
ORDER BY p.product_id;