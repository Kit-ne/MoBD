SELECT DISTINCT
    seller_id AS "ID продавца",
    category_id AS "ID категории"
FROM public.products
ORDER BY seller_id, category_id;