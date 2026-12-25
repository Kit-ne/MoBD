BEGIN;

-- столбец JSONB
ALTER TABLE public.products
    ADD COLUMN IF NOT EXISTS attributes jsonb;

-- Заполняем
UPDATE public.products
SET attributes = CASE category_id
    -- 5: Смартфоны
    WHEN 5 THEN jsonb_build_object(
        'brand',      (ARRAY['Samsung', 'Apple', 'Xiaomi', 'Honor'])[1 + (product_id % 4)],
        'color',      (ARRAY['black', 'white', 'blue', 'green', 'gray'])[1 + (product_id % 5)],
        'storage_gb', (ARRAY[128, 256, 512])[1 + (product_id % 3)],
        'nfc',        (product_id % 2 = 0)
    )
    -- 6: Наушники
    WHEN 6 THEN jsonb_build_object(
        'brand',    (ARRAY['Sony', 'JBL', 'Apple', 'Samsung'])[1 + (product_id % 4)],
        'color',    (ARRAY['black', 'white', 'blue', 'red', 'gray'])[1 + (product_id % 5)],
        'wireless', (product_id % 3 <> 0),
        'anc',      (product_id % 2 = 0)
    )
    -- 7: Ноутбуки
    WHEN 7 THEN jsonb_build_object(
        'brand',      (ARRAY['Lenovo', 'ASUS', 'Apple', 'HP'])[1 + (product_id % 4)],
        'ram_gb',     (ARRAY[8, 16, 32])[1 + (product_id % 3)],
        'ssd_gb',     (ARRAY[256, 512, 1024])[1 + (product_id % 3)],
        'screen_in',  (ARRAY[13.3, 14.0, 15.6, 16.0])[1 + (product_id % 4)]
    )
    -- 8: Худи, 9: Кроссовки, 10: Куртки
    WHEN 8 THEN jsonb_build_object(
        'color',    (ARRAY['black', 'white', 'gray', 'beige', 'green'])[1 + (product_id % 5)],
        'size',     (ARRAY['XS', 'S', 'M', 'L', 'XL'])[1 + (product_id % 5)],
        'material', (ARRAY['cotton', 'fleece'])[1 + (product_id % 2)]
    )
    WHEN 9 THEN jsonb_build_object(
        'brand', (ARRAY['Nike', 'Adidas', 'Puma', 'New Balance'])[1 + (product_id % 4)],
        'color', (ARRAY['black', 'white', 'red', 'blue', 'gray'])[1 + (product_id % 5)],
        'size',  38 + (product_id % 8)
    )
    WHEN 10 THEN jsonb_build_object(
        'color',  (ARRAY['black', 'navy', 'olive', 'beige', 'brown'])[1 + (product_id % 5)],
        'size',   (ARRAY['S', 'M', 'L', 'XL'])[1 + (product_id % 4)],
        'season', (ARRAY['winter', 'demi'])[1 + (product_id % 2)]
    )
    -- 11: Посуда, 12: Светильники
    WHEN 11 THEN jsonb_build_object(
        'material',   (ARRAY['ceramic', 'glass', 'steel'])[1 + (product_id % 3)],
        'color',      (ARRAY['white', 'black', 'transparent', 'gray'])[1 + (product_id % 4)],
        'dishwasher', (product_id % 2 = 0)
    )
    WHEN 12 THEN jsonb_build_object(
        'power_w', (ARRAY[6, 9, 12, 18])[1 + (product_id % 4)],
        'color',   (ARRAY['white', 'black', 'gold'])[1 + (product_id % 3)],
        'dimmable', (product_id % 2 = 0)
    )
    -- 13: Гантели, 14: Коврики
    WHEN 13 THEN jsonb_build_object(
        'weight_kg', (ARRAY[2, 5, 10, 15, 20])[1 + (product_id % 5)],
        'material',  (ARRAY['cast iron', 'rubber', 'vinyl'])[1 + (product_id % 3)]
    )
    WHEN 14 THEN jsonb_build_object(
        'length_cm',    (ARRAY[170, 180, 190])[1 + (product_id % 3)],
        'thickness_mm', (ARRAY[4, 6, 8, 10])[1 + (product_id % 4)],
        'color',        (ARRAY['black', 'purple', 'blue', 'green'])[1 + (product_id % 4)]
    )
    ELSE '{}'::jsonb
END;

ANALYZE public.products;

COMMIT;

-- проверка
SELECT product_id, product_name, category_id, attributes
FROM public.products
WHERE category_id IN (5, 7, 9, 13)
ORDER BY category_id, product_id
LIMIT 12;