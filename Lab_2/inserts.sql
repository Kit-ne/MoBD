BEGIN;


TRUNCATE TABLE
    public.product_in_order,
    public.delivery,
    public.product_in_cart,
    public.favorit_product,
    public.orders,
    public.cart,
    public.products,
    public.address,
    public.seller,
    public.category,
    public.users
RESTART IDENTITY CASCADE;


INSERT INTO public.users (user_name, user_phone, user_email)
VALUES
    ('korshunov_a',  '+79161010101', 'korshunov.a@example.com'),
    ('mira_belova',  '+79161010102', 'mira.belova@example.com'),
    ('denis_krot',   '+79161010103', 'denis.krot@example.com'),
    ('sonya_ray',    '+79161010104', 'sonya.ray@example.com'),
    ('timur_v',      '+79161010105', 'timur.v@example.com'),
    ('nastya_nord',  '+79161010106', 'nastya.nord@example.com'),
    ('gleb_orlov',   '+79161010107', 'gleb.orlov@example.com'),
    ('dasha_k',      '+79161010108', 'dasha.k@example.com'),
    ('roma_sokol',   '+79161010109', 'roma.sokol@example.com'),
    ('alina_fox',    '+79161010110', 'alina.fox@example.com'),
    ('egor_bystrov', '+79161010111', 'egor.bystrov@example.com'),
    ('polina_m',     '+79161010112', 'polina.m@example.com'),
    ('kirill_zet',   '+79161010113', 'kirill.zet@example.com'),
    ('lera_volkova', '+79161010114', 'lera.volkova@example.com'),
    ('artem_grom',   '+79161010115', 'artem.grom@example.com'),
    ('vika_sneg',    '+79161010116', 'vika.sneg@example.com'),
    ('nikita_l',     '+79161010117', 'nikita.l@example.com'),
    ('katya_bravo',  '+79161010118', 'katya.bravo@example.com'),
    ('max_dronov',   '+79161010119', 'max.dronov@example.com'),
    ('yulia_keda',   '+79161010120', 'yulia.keda@example.com')
RETURNING user_id, user_name;


INSERT INTO public.category (category_name, parent_id)
VALUES
    ('Электроника', NULL),
    ('Одежда', NULL),
    ('Дом и кухня', NULL),
    ('Спорт', NULL)
RETURNING category_id, category_name;


INSERT INTO public.category (category_name, parent_id)
VALUES
    ('Смартфоны', 1),
    ('Наушники', 1),
    ('Ноутбуки', 1),
    ('Худи', 2),
    ('Кроссовки', 2),
    ('Куртки', 2),
    ('Посуда', 3),
    ('Светильники', 3),
    ('Гантели', 4),
    ('Коврики', 4)
RETURNING category_id, category_name, parent_id;


INSERT INTO public.seller (user_id, inn)
VALUES
    (3,  '7704123456'),
    (7,  '781234567890'),
    (11, '5024987654'),
    (16, '667109876543'),
    (19, '7728456123')
RETURNING seller_id, user_id, inn;


INSERT INTO public.address (user_id, adress_description, city, street, house, floor, apartment)
VALUES
    (1,  'Домофон 12, 1 подъезд',         'Москва',          'ул. Покровка',           '28',  3,  12),
    (2,  'Код калитки 4580',              'Санкт-Петербург', 'ул. Рубинштейна',        '15',  4,  27),
    (3,  'Оставить у консьержа',          'Казань',          'ул. Баумана',            '44',  2,  8),
    (4,  'Вход со двора, 2 подъезд',      'Екатеринбург',    'ул. Малышева',           '51',  7,  64),
    (5,  'Домофон не работает, звонить',  'Новосибирск',     'Красный проспект',       '82',  5,  39),
    (6,  '3 подъезд, лифт грузовой',      'Нижний Новгород', 'ул. Большая Покровская', '32',  6,  52),
    (7,  'Домофон 19К',                   'Краснодар',       'ул. Красная',            '118', 2,  19),
    (8,  'После 18:00',                   'Самара',          'ул. Ленинградская',      '64',  3,  21),
    (9,  '2 подъезд, домофон 88',         'Ростов-на-Дону',  'ул. Большая Садовая',    '94',  8,  88),
    (10, 'Охрана на шлагбауме',           'Уфа',             'ул. Ленина',             '70',  4,  33),
    (11, '1 подъезд, направо',            'Воронеж',         'проспект Революции',     '39',  5,  41),
    (12, 'Домофон 104',                   'Пермь',           'ул. Ленина',             '58',  9,  104),
    (13, 'Позвонить за 15 минут',         'Красноярск',      'проспект Мира',          '91',  6,  47),
    (14, 'Цоколь, дверь с табличкой',     'Волгоград',       'проспект Ленина',        '25',  0,  3),
    (15, '4 подъезд, домофон 73',         'Тюмень',          'ул. Республики',         '142', 7,  73),
    (16, 'Домофон 15',                    'Калининград',     'проспект Мира',          '68',  2,  15),
    (17, 'Вход со стороны сквера',        'Ярославль',       'ул. Кирова',             '10',  3,  18),
    (18, '2 подъезд, 5 этаж',             'Сочи',            'ул. Навагинская',        '14',  5,  44),
    (19, 'Домофон 61',                    'Иркутск',         'ул. Карла Маркса',       '37',  4,  61),
    (20, 'Оставить у двери',              'Владивосток',     'ул. Светланская',        '55',  6,  50)
RETURNING address_id, user_id, city;


INSERT INTO public.cart (user_id)
SELECT user_id
FROM public.users
RETURNING cart_id, user_id;


INSERT INTO public.products (
    product_name,
    article,
    product_description,
    product_picture,
    product_price,
    seller_id,
    category_id
)
SELECT
    'Товар #' || i,
    100000 + i,
    CASE
        WHEN i % 15 = 0 THEN NULL
        ELSE 'Описание товара #' || i
    END,
    'https://example.com/product_' || i || '.jpg',
    500 + floor(random() * 50000)::integer,
    1 + floor(random() * 5)::integer,
    5 + floor(random() * 10)::integer
FROM generate_series(1, 1500) AS i;


INSERT INTO public.favorit_product (user_id, product_id)
SELECT
    u.user_id,
    1 + floor(random() * 1500)::integer
FROM public.users AS u
CROSS JOIN generate_series(1, 20) AS n
WHERE (u.user_id % 10 >= 5 AND n = 1)
   OR (u.user_id % 10 IN (6, 7) AND n <= 4)
   OR (u.user_id % 10 IN (8, 9))
ON CONFLICT (user_id, product_id) DO NOTHING;


INSERT INTO public.orders (
    order_number,
    is_paid,
    order_time,
    finish_price,
    user_id
)
SELECT
    'ORD-' || u.user_id || '-' || n,
    random() < 0.75,
    now() - (random() * interval '365 days'),
    1000,
    u.user_id
FROM public.users AS u
CROSS JOIN generate_series(1, 320) AS n
WHERE (u.user_id % 10 IN (2, 3) AND n <= (random() * 25 + 1)::integer)
   OR (u.user_id % 10 IN (4, 5) AND n <= (random() * 100 + 1)::integer)
   OR (u.user_id % 10 IN (6, 7) AND n <= (random() * 200 + 1)::integer)
   OR (u.user_id % 10 IN (8, 9) AND n <= (random() * 320 + 1)::integer)
RETURNING order_id, user_id, order_number;


INSERT INTO public.product_in_order (
    order_id,
    product_id,
    amount,
    order_price
)
SELECT
    raw.order_id,
    p.product_id,
    1 + floor(random() * 3)::integer,
    p.product_price
FROM (
    SELECT
        o.order_id,
        n,
        1 + floor(random() * 1500 + (o.order_id * 0) + (n * 0))::integer AS picked_product_id
    FROM public.orders AS o
    CROSS JOIN generate_series(1, 30) AS n
    WHERE n <= (random() * 5 + 1)::integer
       OR (o.order_id % 10 IN (4, 5, 6) AND n <= (random() * 15 + 1)::integer)
       OR (o.order_id % 10 IN (7, 8, 9) AND n <= (random() * 30 + 1)::integer)
) AS raw
JOIN public.products AS p
    ON p.product_id = raw.picked_product_id
ON CONFLICT (product_id, order_id) DO NOTHING;


UPDATE public.orders AS o
SET finish_price = sub.total
FROM (
    SELECT
        order_id,
        SUM(amount * order_price) AS total
    FROM public.product_in_order
    GROUP BY order_id
) AS sub
WHERE o.order_id = sub.order_id;


INSERT INTO public.product_in_cart (
    cart_id,
    product_id,
    amount
)
SELECT
    c.cart_id,
    1 + floor(random() * 1500)::integer,
    1 + floor(random() * 3)::integer
FROM public.cart AS c
CROSS JOIN generate_series(1, 5) AS n
WHERE (c.cart_id % 10 IN (4, 5) AND n = 1)
   OR (c.cart_id % 10 IN (6, 7) AND n <= 3)
   OR (c.cart_id % 10 IN (8, 9))
ON CONFLICT (cart_id, product_id) DO NOTHING;


INSERT INTO public.delivery (
    tracking_number,
    delivery_date,
    order_id,
    address_id
)
SELECT
    CASE
        WHEN o.is_paid THEN 'TRK-' || (100000 + o.order_id)
        ELSE NULL
    END,
    o.order_time + interval '2 days' + (random() * interval '5 days'),
    o.order_id,
    a.address_id
FROM public.orders AS o
JOIN public.address AS a
    ON a.user_id = o.user_id
ON CONFLICT (order_id) DO NOTHING;


COMMIT;