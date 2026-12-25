CREATE OR REPLACE VIEW public.v_product_catalog AS
SELECT
    p.product_id,
    p.article,
    p.product_name,
    p.product_price,
    c.category_name,
    u.user_name AS seller_name,
    s.inn AS seller_inn
FROM public.products AS p
LEFT JOIN public.category AS c
    ON c.category_id = p.category_id
INNER JOIN public.seller AS s
    ON s.seller_id = p.seller_id
INNER JOIN public.users AS u
    ON u.user_id = s.user_id;

-- Демонстрация обращения к представлению:
SELECT *
FROM public.v_product_catalog
WHERE category_name = 'Смартфоны'
ORDER BY product_price ASC
LIMIT 10;