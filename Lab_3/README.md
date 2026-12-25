# Выполнение лабораторной работы номер 3

Составление многотабличных и аналитических запросов к базе данных маркетплейса, а также создание представлений (`VIEW`) для типовых отчётов.

Используемые файлы:
- `marketplace_BD.sql` - структура БД (ЛР №1);
- `inserts.sql` - тестовые данные (ЛР №2);
- `analytics.sql` - запросы и представления (ЛР №3).

---

### 1. Внутреннее соединение (`INNER JOIN`) нескольких таблиц

**Назначение:** получить каталог товаров с названием категории, ИНН продавца и его именем пользователя (объединение 4 таблиц: `products`, `category`, `seller`, `users`).

```sql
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
```

**Фрагмент результата:**

| product_id | product_name | product_price | category_name | seller_id | seller_inn | seller_name |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Товар #1 | 22687 | Наушники | 3 | 5024987654 | egor_bystrov |
| 2 | Товар #2 | 39808 | Куртки | 1 | 7704123456 | denis_krot |
| 3 | Товар #3 | 32332 | Светильники | 2 | 781234567890 | gleb_orlov |
| 4 | Товар #4 | 1713 | Ноутбуки | 5 | 7728456123 | max_dronov |
| 5 | Товар #5 | 2217 | Коврики | 5 | 7728456123 | max_dronov |
| 6 | Товар #6 | 7749 | Кроссовки | 5 | 7728456123 | max_dronov |
| 7 | Товар #7 | 18245 | Коврики | 3 | 5024987654 | egor_bystrov |
| 8 | Товар #8 | 41306 | Ноутбуки | 1 | 7704123456 | denis_krot |
| 9 | Товар #9 | 26933 | Гантели | 2 | 781234567890 | gleb_orlov |
| 10 | Товар #10 | 38341 | Коврики | 1 | 7704123456 | denis_krot |
| 11 | Товар #11 | 25633 | Коврики | 4 | 667109876543 | vika_sneg |
| 12 | Товар #12 | 48089 | Смартфоны | 1 | 7704123456 | denis_krot |
| 13 | Товар #13 | 2739 | Кроссовки | 5 | 7728456123 | max_dronov |

---

### 2. `LEFT JOIN` - строки без соответствий

**Назначение:** найти пользователей, у которых ещё нет ни одного заказа.

```sql
SELECT
    u.user_id,
    u.user_name,
    u.user_email
FROM public.users AS u
LEFT JOIN public.orders AS o
    ON o.user_id = u.user_id
WHERE o.order_id IS NULL
ORDER BY u.user_id;
```

**Фрагмент результата:**

| user_id | user_name | user_email |
| :--- | :--- | :--- |
| 1 | korshunov_a | korshunov.a@example.com |
| 10 | alina_fox | alina.fox@example.com |
| 11 | egor_bystrov | egor.bystrov@example.com |
| 20 | yulia_keda | yulia.keda@example.com |


---

### 3. Группировка и агрегация (`GROUP BY`)

**Назначение:** посчитать количество товаров и среднюю цену по каждой категории.

```sql
SELECT
    c.category_id,
    c.category_name,
    COUNT(p.product_id) AS products_count,
    ROUND(AVG(p.product_price), 2) AS avg_price
FROM public.category AS c
LEFT JOIN public.products AS p
    ON p.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_id;
```

**Фрагмент результата:**

| category_id | category_name | products_count | avg_price |
| :--- | :--- | :--- | :--- |
| 1 | Электроника | 0 | NULL |
| 2 | Одежда | 0 | NULL |
| 3 | Дом и кухня | 0 | NULL |
| 4 | Спорт | 0 | NULL |
| 5 | Смартфоны | 159 | 27242.23 |
| 6 | Наушники | 134 | 25992.16 |
| 7 | Ноутбуки | 132 | 24420.49 |
| 8 | Худи | 150 | 23794.67 |

*(У корневых категорий `1–4` отображаются `0` и `NULL`, так как все товары привязаны непосредственно к подкатегориям. Для агрегации с учётом всех вложенных подкатегорий можно использовать рекурсивный CTE.)*

---

### 4. Фильтрация групп (`HAVING`)

**Назначение:** вывести продавцов, чья выручка по оплаченным заказам превышает 80 000 000.

```sql
SELECT
    s.seller_id,
    u.user_name AS seller_name,
    s.inn,
    SUM(pio.amount) AS total_units_sold,
    SUM(pio.amount * pio.order_price) AS total_revenue
FROM public.seller AS s
INNER JOIN public.users AS u
    ON u.user_id = s.user_id
INNER JOIN public.products AS p
    ON p.seller_id = s.seller_id
INNER JOIN public.product_in_order AS pio
    ON pio.product_id = p.product_id
INNER JOIN public.orders AS o
    ON o.order_id = pio.order_id
WHERE o.is_paid = TRUE
GROUP BY s.seller_id, u.user_name, s.inn
HAVING SUM(pio.amount * pio.order_price) > 80000000
ORDER BY total_revenue DESC;
```

**Фрагмент результата:**

| seller_id | seller_name | inn | total_units_sold | total_revenue |
| :--- | :--- | :--- | :--- | :--- |
| 5 | max_dronov | 7728456123 | 3480 | 89058519 |
| 3 | egor_bystrov | 5024987654 | 3411 | 86724180 |
| 2 | gleb_orlov | 781234567890 | 3408 | 86001157 |
| 1 | denis_krot | 7704123456 | 3115 | 83457349 |
| 4 | vika_sneg | 667109876543 | 3303 | 80952805 |

---

### 5. Подзапросы

#### 5.1. Скалярный подзапрос
**Назначение:** вывести товары с ценой выше средней по всему каталогу.

```sql
SELECT
    product_id,
    product_name,
    product_price
FROM public.products
WHERE product_price > (
    SELECT AVG(product_price)
    FROM public.products
)
ORDER BY product_price DESC;
```

**Фрагмент результата:** *(для демонстрации товары из разных категорий)*

| product_id | product_name | product_price |
| :--- | :--- | :--- |
| 221 | Товар #221 | 50489 |
| 817 | Товар #817 | 50479 |
| 583 | Товар #583 | 50466 |
| 41 | Товар #41 | 50449 |
| 514 | Товар #514 | 50439 |
| 1295 | Товар #1295 | 50428 |
| 1347 | Товар #1347 | 50387 |
| 973 | Товар #973 | 50352 |
| 554 | Товар #554 | 50276 |
| 493 | Товар #493 | 50273 |
| 1368 | Товар #1368 | 50259 |
| 802 | Товар #802 | 50236 |
| 770 | Товар #770 | 50220 |
| 499 | Товар #499 | 50203 |
| 1378 | Товар #1378 | 50189 |

---

#### 5.2. Подзапрос с `IN`
**Назначение:** найти товары, относящиеся к подкатегориям раздела «Электроника» (`parent_id = 1`).

```sql
SELECT
    product_id,
    product_name,
    category_id,
    product_price
FROM public.products
WHERE category_id IN (
    SELECT category_id
    FROM public.category
    WHERE parent_id = 1
)
ORDER BY category_id, product_id;
```

**Фрагмент результата:**

| product_id | product_name | category_id | product_price |
| :--- | :--- | :--- | :--- |
| 12 | Товар #12 | 5 | 48089 |
| 43 | Товар #43 | 5 | 29717 |
| 53 | Товар #53 | 5 | 5392 |
| 57 | Товар #57 | 5 | 33781 |
| 124 | Товар #124 | 5 | 27883 |
| 132 | Товар #132 | 5 | 45152 |
| 133 | Товар #133 | 5 | 44236 |
| 139 | Товар #139 | 5 | 10355 |
| 142 | Товар #142 | 5 | 29842 |
| 166 | Товар #166 | 5 | 21489 |
| 176 | Товар #176 | 5 | 14229 |
| 187 | Товар #187 | 5 | 17568 |
| 188 | Товар #188 | 5 | 5273 |
| 191 | Товар #191 | 5 | 24976 |
| 195 | Товар #195 | 5 | 20266 |

---

#### 5.3. Подзапрос с `EXISTS` (коррелированный)
**Назначение:** выбрать пользователей, у которых есть хотя бы один оплаченный заказ.

```sql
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
```

**Фрагмент результата:**

| user_id | user_name | user_email |
| :--- | :--- | :--- |
| 2 | mira_belova | mira.belova@example.com |
| 3 | denis_krot | denis.krot@example.com |
| 4 | sonya_ray | sonya.ray@example.com |
| 5 | timur_v | timur.v@example.com |
| 6 | nastya_nord | nastya.nord@example.com |
| 7 | gleb_orlov | gleb.orlov@example.com |
| 8 | dasha_k | dasha.k@example.com |
| 9 | roma_sokol | roma.sokol@example.com |
| 12 | polina_m | polina.m@example.com |
| 13 | kirill_zet | kirill.zet@example.com |
| 14 | lera_volkova | lera.volkova@example.com |
| 15 | artem_grom | artem.grom@example.com |

---

### 6. Обобщённые табличные выражения (CTE)

#### 6.1. Многошаговый CTE
**Назначение:** найти покупателей, чья сумма оплаченных заказов выше средней суммы трат среди всех платящих покупателей.

```sql
WITH customer_stats AS (
    SELECT
        o.user_id,
        COUNT(o.order_id) AS paid_orders_count,
        SUM(o.finish_price) AS total_spent
    FROM public.orders AS o
    WHERE o.is_paid = TRUE
    GROUP BY o.user_id
),
avg_stats AS (
    SELECT
        ROUND(AVG(total_spent), 2) AS avg_spent
    FROM customer_stats
)
SELECT
    u.user_id,
    u.user_name,
    cs.paid_orders_count,
    cs.total_spent,
    a.avg_spent
FROM customer_stats AS cs
INNER JOIN public.users AS u
    ON u.user_id = cs.user_id
CROSS JOIN avg_stats AS a
WHERE cs.total_spent > a.avg_spent
ORDER BY cs.total_spent DESC;
```

**Фрагмент результата:**

| user_id | user_name | paid_orders_count | total_spent | avg_spent |
| :--- | :--- | :--- | :--- | :--- |
| 18 | katya_bravo | 134 | 58585681 | 26637125.63 |
| 8 | dasha_k | 120 | 58132251 | 26637125.63 |
| 9 | roma_sokol | 123 | 53871897 | 26637125.63 |
| 19 | max_dronov | 112 | 47021899 | 26637125.63 |
| 17 | nikita_l | 75 | 33232764 | 26637125.63 |
| 16 | vika_sneg | 75 | 32503025 | 26637125.63 |
| 7 | gleb_orlov | 68 | 32496183 | 26637125.63 |
| 6 | nastya_nord | 67 | 31551202 | 26637125.63 |

---

#### 6.2. Рекурсивный CTE (`WITH RECURSIVE`)
**Назначение:** обойти дерево категорий с вычислением уровня вложенности и полного пути от корневой категории.

```sql
WITH RECURSIVE category_tree AS (
    SELECT
        category_id,
        category_name,
        parent_id,
        0 AS level,
        category_name AS full_path
    FROM public.category
    WHERE parent_id IS NULL

    UNION ALL

    SELECT
        c.category_id,
        c.category_name,
        c.parent_id,
        ct.level + 1 AS level,
        ct.full_path || ' -> ' || c.category_name AS full_path
    FROM public.category AS c
    INNER JOIN category_tree AS ct
        ON c.parent_id = ct.category_id
)
SELECT
    category_id,
    category_name,
    parent_id,
    level,
    full_path
FROM category_tree
ORDER BY full_path;
```

**Фрагмент результата:**

| category_id | category_name | parent_id | level | full_path |
| :--- | :--- | :--- | :--- | :--- |
| 751 | 100751 | Товар #751 | 587 | Смартфоны | vika_sneg | 667109876543 |
| 1430 | 101430 | Товар #1430 | 963 | Смартфоны | gleb_orlov | 781234567890 |
| 223 | 100223 | Товар #223 | 1040 | Смартфоны | max_dronov | 7728456123 |
| 340 | 100340 | Товар #340 | 1532 | Смартфоны | gleb_orlov | 781234567890 |
| 930 | 100930 | Товар #930 | 1682 | Смартфоны | egor_bystrov | 5024987654 |
| 574 | 100574 | Товар #574 | 2470 | Смартфоны | vika_sneg | 667109876543 |
| 828 | 100828 | Товар #828 | 2480 | Смартфоны | gleb_orlov | 781234567890 |
| 462 | 100462 | Товар #462 | 3263 | Смартфоны | egor_bystrov | 5024987654 |
| 1469 | 101469 | Товар #1469 | 3905 | Смартфоны | vika_sneg | 667109876543 |
| 776 | 100776 | Товар #776 | 4347 | Смартфоны | gleb_orlov | 781234567890 |


---

### 7. Представления (`VIEW`)

#### Представление 1: `v_product_catalog`
**Назначение:** готовая витрина товаров с категорией и данными продавца для повторного использования в запросах.

```sql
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

-- Демонстрация обращения:
SELECT *
FROM public.v_product_catalog
WHERE category_name = 'Смартфоны'
ORDER BY product_price ASC
LIMIT 10;
```

**Фрагмент результата:**

| product_id | article | product_name | product_price | category_name | seller_name | seller_inn |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 751 | 100751 | Товар #751 | 587 | Смартфоны | vika_sneg | 667109876543 |
| 1430 | 101430 | Товар #1430 | 963 | Смартфоны | gleb_orlov | 781234567890 |
| 223 | 100223 | Товар #223 | 1040 | Смартфоны | max_dronov | 7728456123 |
| 340 | 100340 | Товар #340 | 1532 | Смартфоны | gleb_orlov | 781234567890 |
| 930 | 100930 | Товар #930 | 1682 | Смартфоны | egor_bystrov | 5024987654 |
| 574 | 100574 | Товар #574 | 2470 | Смартфоны | vika_sneg | 667109876543 |
| 828 | 100828 | Товар #828 | 2480 | Смартфоны | gleb_orlov | 781234567890 |
| 462 | 100462 | Товар #462 | 3263 | Смартфоны | egor_bystrov | 5024987654 |
| 1469 | 101469 | Товар #1469 | 3905 | Смартфоны | vika_sneg | 667109876543 |
| 776 | 100776 | Товар #776 | 4347 | Смартфоны | gleb_orlov | 781234567890 |

---

#### Представление 2: `v_seller_sales_report`
**Назначение:** сводный аналитический отчёт по продажам и выручке продавцов (учитываются только оплаченные заказы).

```sql
CREATE OR REPLACE VIEW public.v_seller_sales_report AS
SELECT
    s.seller_id,
    u.user_name AS seller_name,
    s.inn,
    COUNT(DISTINCT o.order_id) AS orders_count,
    COALESCE(SUM(pio.amount), 0) AS total_units_sold,
    COALESCE(SUM(pio.amount * pio.order_price), 0) AS total_revenue
FROM public.seller AS s
INNER JOIN public.users AS u
    ON u.user_id = s.user_id
LEFT JOIN public.products AS p
    ON p.seller_id = s.seller_id
LEFT JOIN public.product_in_order AS pio
    ON pio.product_id = p.product_id
LEFT JOIN public.orders AS o
    ON o.order_id = pio.order_id
   AND o.is_paid = TRUE
GROUP BY s.seller_id, u.user_name, s.inn;

-- Демонстрация обращения:
SELECT *
FROM public.v_seller_sales_report
ORDER BY total_revenue DESC;
```

**Фрагмент результата:**

| seller_id | seller_name | inn | orders_count | total_units_sold | total_revenue |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 5 | max_dronov | 7728456123 | 729 | 4747 | 120867923 |
| 2 | gleb_orlov | 781234567890 | 716 | 4727 | 118817008 |
| 3 | egor_bystrov | 5024987654 | 727 | 4660 | 117789539 |
| 1 | denis_krot | 7704123456 | 709 | 4312 | 117536892 |
| 4 | vika_sneg | 667109876543 | 711 | 4449 | 108260756 |

---

### Порядок запуска

1. Выполнить `marketplace_BD.sql` (создание схемы БД).
2. Выполнить `inserts.sql` (наполнение тестовыми данными).
3. Выполнить `select_N.sql` (запросы, представления и обращения к ним).