-- Выручка продавца за год
SELECT public.get_seller_revenue(1, CURRENT_DATE - 365, CURRENT_DATE) AS seller_1_revenue;

-- Выручка по всем продавцам за год
SELECT
    s.seller_id,
    u.user_name AS seller_name,
    public.get_seller_revenue(s.seller_id, CURRENT_DATE - 365, CURRENT_DATE) AS revenue_year
FROM public.seller AS s
INNER JOIN public.users AS u
    ON u.user_id = s.user_id
ORDER BY revenue_year DESC;