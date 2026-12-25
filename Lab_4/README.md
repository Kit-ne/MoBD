# Выполнение лабораторной работы номер 4

Реализация аналитических запросов к базе данных маркетплейса с использованием оконных функций PostgreSQL.

Используемые файлы:
- `marketplace_BD.sql` — структура БД (ЛР №1);
- `inserts.sql` — тестовые данные (ЛР №2);
- `windows.sql` — аналитические запросы с оконными функциями (ЛР №4).

---

### 1. Рейтинг товаров по цене внутри категории (`ROW_NUMBER`, `RANK`, `DENSE_RANK`)

**Назначение:** проранжировать товары по убыванию цены внутри каждой категории с помощью трёх ранжирующих функций.

```sql
SELECT
    c.category_name,
    p.product_name,
    p.product_price,
    ROW_NUMBER() OVER w AS rn,
    RANK() OVER w AS rnk,
    DENSE_RANK() OVER w AS dense_rnk
FROM public.products AS p
INNER JOIN public.category AS c
    ON c.category_id = p.category_id
WINDOW w AS (
    PARTITION BY p.category_id
    ORDER BY p.product_price DESC
)
ORDER BY c.category_name, p.product_price DESC, p.product_id;
```

**Различие результатов на строках с равными значениями:**

Например, для цен `1000, 1000, 900, 800`:

| Функция | Результат | Поведение |
| :--- | :--- | :--- |
| `ROW_NUMBER()` | `1, 2, 3, 4` | Всегда присваивает уникальные последовательные номера независимо от совпадения значений |
| `RANK()` | `1, 1, 3, 4` | Присваивает одинаковый ранг равным строкам, но пропускает следующие номера |
| `DENSE_RANK()` | `1, 1, 2, 3` | Присваивает одинаковый ранг равным строкам без пропусков номеров |

**Фрагмент результата:**

| category_name | product_name | product_price | rn | rnk | dense_rnk |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Гантели | Товар #1347 | 50387 | 1 | 1 | 1 |
| Гантели | Товар #1368 | 50259 | 2 | 2 | 2 |
| Гантели | Товар #378 | 50111 | 3 | 3 | 3 |
| Гантели | Товар #1406 | 50021 | 4 | 4 | 4 |
| Коврики | Товар #642 | 25603 | 84 | 84 | 84 |
| Коврики | Товар #1201 | 25236 | 85 | 85 | 85 |
| Коврики | Товар #806 | 24931 | 86 | 86 | 86 |
| Коврики | Товар #781 | 23956 | 87 | 87 | 87 |
| Кроссовки | Товар #254 | 29718 | 65 | 65 | 65 |
| Кроссовки | Товар #593 | 29673 | 66 | 66 | 66 |
| Кроссовки | Товар #298 | 29624 | 67 | 67 | 67 |

---

### 2. Топ-3 самых дорогих товара в каждой категории

**Назначение:** пронумеровать товары по убыванию цены внутри каждой категории и отфильтровать первые три позиции с помощью CTE.

```sql
WITH ranked_products AS (
    SELECT
        c.category_name,
        p.product_id,
        p.product_name,
        p.product_price,
        ROW_NUMBER() OVER (
            PARTITION BY p.category_id
            ORDER BY p.product_price DESC, p.product_id ASC
        ) AS rn
    FROM public.products AS p
    INNER JOIN public.category AS c
        ON c.category_id = p.category_id
)
SELECT
    category_name,
    product_id,
    product_name,
    product_price,
    rn
FROM ranked_products
WHERE rn <= 3
ORDER BY category_name, rn;
```

**Фрагмент результата:**

| category_name | product_id | product_name | product_price | rn |
| :--- | :--- | :--- | :--- | :--- |
| Гантели | 1347 | Товар #1347 | 50387 | 1 |
| Гантели | 1368 | Товар #1368 | 50259 | 2 |
| Гантели | 378 | Товар #378 | 50111 | 3 |
| Коврики | 583 | Товар #583 | 50466 | 1 |
| Коврики | 1378 | Товар #1378 | 50189 | 2 |
| Коврики | 239 | Товар #239 | 49905 | 3 |
| Кроссовки | 493 | Товар #493 | 50273 | 1 |
| Кроссовки | 770 | Товар #770 | 50220 | 2 |
| Кроссовки | 163 | Товар #163 | 50029 | 3 |
| Куртки | 973 | Товар #973 | 50352 | 1 |
| Куртки | 802 | Товар #802 | 50236 | 2 |
| Куртки | 1445 | Товар #1445 | 49994 | 3 |
| Наушники | 564 | Товар #564 | 49885 | 1 |
| Наушники | 483 | Товар #483 | 49679 | 2 |
| Наушники | 20 | Товар #20 | 49592 | 3 |

---

### 3. Нарастающий итог выручки по дням

**Назначение:** вычислить дневную выручку по оплаченным заказам и накопительный итог с первого дня с помощью оконной агрегатной функции `SUM(...) OVER (...)`.

```sql
SELECT
    o.order_time::date AS day,
    SUM(pio.amount * pio.order_price) AS day_revenue,
    SUM(SUM(pio.amount * pio.order_price)) OVER (
        ORDER BY o.order_time::date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM public.orders AS o
INNER JOIN public.product_in_order AS pio
    ON pio.order_id = o.order_id
WHERE o.is_paid = TRUE
GROUP BY o.order_time::date
ORDER BY day;
```

**Фрагмент результата:**

| day | day_revenue | running_total |
| :--- | :--- | :--- |
| 2025-12-26 | 650680 | 650680 |
| 2025-12-27 | 1520191 | 2170871 |
| 2025-12-28 | 2114145 | 4285016 |
| 2025-12-29 | 2442919 | 6727935 |
| 2025-12-31 | 185164 | 6913099 |
| 2026-01-01 | 401056 | 7314155 |
| 2026-01-02 | 1776376 | 9090531 |
| 2026-01-03 | 1544077 | 10634608 |
| 2026-01-04 | 1941349 | 12575957 |
| 2026-01-05 | 1295838 | 13871795 |
| 2026-01-07 | 2565020 | 16436815 |
| 2026-01-08 | 855919 | 17292734 |
| 2026-01-09 | 879731 | 18172465 |
| 2026-01-10 | 1939298 | 20111763 |
| 2026-01-11 | 1476627 | 21588390 |

---

### 4. Доля выручки каждого продавца в выручке категории

**Назначение:** посчитать выручку каждого продавца внутри каждой категории по оплаченным заказам, общую выручку категории (`SUM(...) OVER (PARTITION BY ...)`) и долю продавца в процентах.

```sql
WITH seller_category_revenue AS (
    SELECT
        c.category_id,
        c.category_name,
        s.seller_id,
        u.user_name AS seller_name,
        SUM(pio.amount * pio.order_price) AS seller_revenue
    FROM public.orders AS o
    INNER JOIN public.product_in_order AS pio
        ON pio.order_id = o.order_id
    INNER JOIN public.products AS p
        ON p.product_id = pio.product_id
    INNER JOIN public.category AS c
        ON c.category_id = p.category_id
    INNER JOIN public.seller AS s
        ON s.seller_id = p.seller_id
    INNER JOIN public.users AS u
        ON u.user_id = s.user_id
    WHERE o.is_paid = TRUE
    GROUP BY c.category_id, c.category_name, s.seller_id, u.user_name
)
SELECT
    category_name,
    seller_name,
    seller_revenue,
    SUM(seller_revenue) OVER (PARTITION BY category_id) AS category_revenue,
    ROUND(
        seller_revenue * 100.0 / NULLIF(SUM(seller_revenue) OVER (PARTITION BY category_id), 0),
        2
    ) AS share_pct
FROM seller_category_revenue
ORDER BY category_name, share_pct DESC;
```

**Фрагмент результата:**

| category_name | seller_name | seller_revenue | category_revenue | share_pct |
| :--- | :--- | :--- | :--- | :--- |
| Гантели | gleb_orlov | 10318053 | 41596661 | 24.81 |
| Гантели | max_dronov | 10049789 | 41596661 | 24.16 |
| Гантели | vika_sneg | 9414545 | 41596661 | 22.63 |
| Гантели | denis_krot | 7127308 | 41596661 | 17.13 |
| Гантели | egor_bystrov | 4686966 | 41596661 | 11.27 |
| Коврики | egor_bystrov | 12860391 | 52325196 | 24.58 |
| Коврики | max_dronov | 11466237 | 52325196 | 21.91 |
| Коврики | vika_sneg | 11086663 | 52325196 | 21.19 |
| Коврики | gleb_orlov | 10115595 | 52325196 | 19.33 |
| Коврики | denis_krot | 6796310 | 52325196 | 12.99 |
| Кроссовки | gleb_orlov | 11475523 | 41497233 | 27.65 |
| Кроссовки | egor_bystrov | 9398629 | 41497233 | 22.65 |
| Кроссовки | max_dronov | 7518750 | 41497233 | 18.12 |
| Кроссовки | denis_krot | 6859410 | 41497233 | 16.53 |
| Кроссовки | vika_sneg | 6244921 | 41497233 | 15.05 |

---

### 5. Сравнение выручки по дням (`LAG`, `LEAD` и прирост)

**Назначение:** рядом с выручкой текущего дня вывести выручку предыдущего (`LAG`) и следующего (`LEAD`) дня, а также абсолютный (`diff_from_prev`) и относительный (`growth_pct`, %) прирост к предыдущему дню.

```sql
WITH daily_revenue AS (
    SELECT
        o.order_time::date AS day,
        SUM(pio.amount * pio.order_price) AS day_revenue
    FROM public.orders AS o
    INNER JOIN public.product_in_order AS pio
        ON pio.order_id = o.order_id
    WHERE o.is_paid = TRUE
    GROUP BY o.order_time::date
)
SELECT
    day,
    day_revenue,
    LAG(day_revenue) OVER w AS prev_day_revenue,
    LEAD(day_revenue) OVER w AS next_day_revenue,
    day_revenue - LAG(day_revenue) OVER w AS diff_from_prev,
    ROUND(
        (day_revenue - LAG(day_revenue) OVER w) * 100.0
        / NULLIF(LAG(day_revenue) OVER w, 0),
        2
    ) AS growth_pct
FROM daily_revenue
WINDOW w AS (ORDER BY day)
ORDER BY day;
```

*(У первого дня `prev_day_revenue`, `diff_from_prev` и `growth_pct` равны `NULL`, а у последнего дня `next_day_revenue` равен `NULL`, так как соседних строк нет.)*

**Фрагмент результата:**

| day | day_revenue | prev_day_revenue | next_day_revenue | diff_from_prev | growth_pct |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 2025-12-26 | 650680 | NULL | 1520191 | NULL | NULL |
| 2025-12-27 | 1520191 | 650680 | 2114145 | 869511 | 133.63 |
| 2025-12-28 | 2114145 | 1520191 | 2442919 | 593954 | 39.07 |
| 2025-12-29 | 2442919 | 2114145 | 185164 | 328774 | 15.55 |
| 2025-12-31 | 185164 | 2442919 | 401056 | -2257755 | -92.42 |
| 2026-01-01 | 401056 | 185164 | 1776376 | 215892 | 116.60 |
| 2026-01-02 | 1776376 | 401056 | 1544077 | 1375320 | 342.92 |
| 2026-01-03 | 1544077 | 1776376 | 1941349 | -232299 | -13.08 |
| 2026-01-04 | 1941349 | 1544077 | 1295838 | 397272 | 25.73 |
| 2026-01-05 | 1295838 | 1941349 | 2565020 | -645511 | -33.25 |
| 2026-01-07 | 2565020 | 1295838 | 855919 | 1269182 | 97.94 |
| 2026-01-08 | 855919 | 2565020 | 879731 | -1709101 | -66.63 |
| 2026-01-09 | 879731 | 855919 | 1939298 | 23812 | 2.78 |
| 2026-01-10 | 1939298 | 879731 | 1476627 | 1059567 | 120.44 |
| 2026-01-11 | 1476627 | 1939298 | 1505901 | -462671 | -23.86 |

---

### 6. Сравнение двух решений: оконная функция и `GROUP BY`

**Задача:** для каждого товара вывести его цену, среднюю цену в его категории и отклонение цены товара от среднего по категории.

#### Способ 1 — оконная функция

```sql
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.product_price,
    ROUND(AVG(p.product_price) OVER (PARTITION BY p.category_id), 2) AS category_avg_price,
    ROUND(p.product_price - AVG(p.product_price) OVER (PARTITION BY p.category_id), 2) AS diff_from_avg
FROM public.products AS p
INNER JOIN public.category AS c
    ON c.category_id = p.category_id
ORDER BY c.category_name, p.product_id;
```

#### Способ 2 — обычная группировка (`GROUP BY` + подзапрос)

```sql
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.product_price,
    ROUND(cat_stats.category_avg_price, 2) AS category_avg_price,
    ROUND(p.product_price - cat_stats.category_avg_price, 2) AS diff_from_avg
FROM public.products AS p
INNER JOIN public.category AS c
    ON c.category_id = p.category_id
INNER JOIN (
    SELECT
        category_id,
        AVG(product_price) AS category_avg_price
    FROM public.products
    GROUP BY category_id
) AS cat_stats
    ON cat_stats.category_id = p.category_id
ORDER BY c.category_name, p.product_id;
```

**Фрагмент результата (идентичен для обоих способов):**

| product_id | product_name | category_name | product_price | category_avg_price | diff_from_avg |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 9 | Товар #9 | Гантели | 26933 | 25300.92 | 1632.08 |
| 21 | Товар #21 | Гантели | 13281 | 25300.92 | -12019.92 |
| 22 | Товар #22 | Гантели | 25478 | 25300.92 | 177.08 |
| 24 | Товар #24 | Гантели | 32451 | 25300.92 | 7150.08 |
| 26 | Товар #26 | Гантели | 49876 | 25300.92 | 24575.08 |
| 39 | Товар #39 | Гантели | 3792 | 25300.92 | -21508.92 |
| 48 | Товар #48 | Гантели | 6344 | 25300.92 | -18956.92 |
| 54 | Товар #54 | Гантели | 36727 | 25300.92 | 11426.08 |
| 66 | Товар #66 | Гантели | 15831 | 25300.92 | -9469.92 |
| 70 | Товар #70 | Гантели | 11416 | 25300.92 | -13884.92 |
| 85 | Товар #85 | Гантели | 4747 | 25300.92 | -20553.92 |
| 87 | Товар #87 | Гантели | 16601 | 25300.92 | -8699.92 |
| 98 | Товар #98 | Гантели | 14611 | 25300.92 | -10689.92 |
| 119 | Товар #119 | Гантели | 10269 | 25300.92 | -15031.92 |
| 151 | Товар #151 | Гантели | 24449 | 25300.92 | -851.92 |

**Почему оконная функция здесь удобнее:**
- `GROUP BY` схлопывает все товары категории в одну строку и теряет детальные записи, поэтому для вывода каждого товара рядом со средним значением приходится писать подзапрос и повторно соединять его с `products` через `JOIN`.
- Оконная функция сохраняет исходные строки товаров и одновременно вычисляет агрегат по разделу `PARTITION BY`, поэтому запрос короче, проще читается и не требует лишнего `JOIN` к той же таблице.

---

### Порядок запуска

1. Выполнить `marketplace_BD.sql` (создание схемы БД).
2. Выполнить `inserts.sql` (наполнение тестовыми данными).
3. Выполнить `windows.sql` (аналитические запросы с оконными функциями).