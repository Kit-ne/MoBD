# Выполнение лабораторной работы номер 2

Заполнение базы данных маркетплейса тестовыми данными и составление запросов на выборку и фильтрацию.

Используемые файлы:
- `marketplace_BD.sql` — создание структуры БД (из лабораторной работы №1);
- `inserts.sql` — наполнение всех таблиц согласованными тестовыми данными;
- `selects_N.sql` — запросы на выборку, фильтрацию, сортировку и пагинацию.

---

### 1. Наполнение базы данных тестовыми данными (`inserts.sql`)

Скрипт выполняется в одной транзакции (`BEGIN; ... COMMIT;`) и начинается с `TRUNCATE TABLE ... RESTART IDENTITY CASCADE`, поэтому его можно безопасно запускать повторно — данные пересоздадутся с нуля со сбросом счётчиков ID.

| Таблица | Способ заполнения | Объём данных | Примечания по согласованности                                                                                  |
| -- | --- | --- |-----------------|
| `users` | `VALUES` | 20 строк | Уникальные `user_phone` и `user_email`                                                                         |
| `category` | `VALUES` (2 этапа) | 14 строк | 4 корневые категории (`parent_id IS NULL`) и 10 подкатегорий                                                   |
| `seller` | `VALUES` | 5 строк | Ссылаются на существующих пользователей, валидные ИНН (1012 цифр)                                              |
| `address` | `VALUES` | 20 строк | По 1 адресу на пользователя, включая цокольный этаж (`floor = 0`)                                              |
| `cart` | `INSERT ... SELECT` | 20 строк | Ровно 1 корзина на каждого пользователя (связь 1:1)                                                            |
| `products` | `generate_series(1, 1500)` | 1 500 строк | Цены > 0, случайные продавцы и подкатегории; часть описаний `NULL` (каждый 15-й)                               |
| `favorit_product` | `CROSS JOIN generate_series` | неравномерно | Обработка дубликатов через `ON CONFLICT DO NOTHING`                                                            |
| `orders` | `CROSS JOIN generate_series(1, 320)` | > 1 000 строк | ~75% оплачены, даты распределены за последний год                                                              |
| `product_in_order` | `CROSS JOIN generate_series(1, 30)` | тысячи строк | `order_price` берётся из `products.product_price`, далее `orders.finish_price` пересчитывается через `UPDATE`  |
| `product_in_cart` | `CROSS JOIN generate_series(1, 5)` | неравномерно | Уникальность пары `(cart_id, product_id)` сохранена через `ON CONFLICT DO NOTHING`                             |
| `delivery` | `INSERT ... SELECT` | 1:1 с `orders` | `tracking_number` заполнен у оплаченных заказов и `NULL` у неоплаченных; `delivery_date` всегда позже `order_time` |

#### Проверка количества строк после заполнения
```sql
SELECT 'users' AS tbl, COUNT(*) FROM public.users
UNION ALL SELECT 'category', COUNT(*) FROM public.category
UNION ALL SELECT 'seller', COUNT(*) FROM public.seller
UNION ALL SELECT 'address', COUNT(*) FROM public.address
UNION ALL SELECT 'cart', COUNT(*) FROM public.cart
UNION ALL SELECT 'products', COUNT(*) FROM public.products
UNION ALL SELECT 'favorit_product', COUNT(*) FROM public.favorit_product
UNION ALL SELECT 'orders', COUNT(*) FROM public.orders
UNION ALL SELECT 'product_in_order', COUNT(*) FROM public.product_in_order
UNION ALL SELECT 'product_in_cart', COUNT(*) FROM public.product_in_cart
UNION ALL SELECT 'delivery', COUNT(*) FROM public.delivery;
```

**Результат выполнения:**



| Таблица | Количество записей |
| --- | --- |
| `users` | 20 |
| `category` | 14 |
| `seller` | 5 |
| `address` | 20 |
| `cart` | 20 |
| `products` | 1500 |
| `favorit_product` | 98 |
| `orders` | 1302 |
| `product_in_order` | 11502 |
| `product_in_cart` | 36 |
| `delivery` | 1302 |


---

### 2. Запросы на выборку и фильтрацию

#### Запрос 1. Уникальные значения (`DISTINCT`) с псевдонимами столбцов
**Назначение:** вывести все уникальные пары "продавец - категория", в которых представлены товары на маркетплейсе, без дубликатов.

```sql
SELECT DISTINCT
   seller_id AS "ID продавца",
   category_id AS "ID категории"
FROM public.products
ORDER BY seller_id, category_id;
```

**Фрагмент результата:**

| ID продавца | ID категории |
| --- | --- |
| 1 | 5 |
| 1 | 6 |
| 1 | 7 |
| 1 | 8 |
| 1 | 9 |
| 1 | 10 |
| 1 | 11 |
| 1 | 12 |
| 1 | 13 |
| 1 | 14 |
| 2 | 5 |
| 2 | 6 |
| 2 | 7 |
| 2 | 8 |
| 2 | 9 |
| 2 | 10 |

---

#### Запрос 2. Фильтрация с `AND` и `OR` со скобками
**Назначение:** найти товары из категорий `5` (Смартфоны) или `6` (Наушники), которые стоят дешевле 20 000 рублей.

```sql
SELECT
   product_id,
   product_name,
   category_id,
   product_price
FROM public.products
WHERE (category_id = 5 OR category_id = 6)
 AND product_price < 20000;
```

**Фрагмент результата:**

| product_id | product_name | category_id | product_price |
| :--- | :--- | :--- | :--- |
| 18 | Товар #18 | 6 | 19422 |
| 29 | Товар #29 | 6 | 4746 |
| 51 | Товар #51 | 6 | 14256 |
| 53 | Товар #53 | 5 | 5392 |
| 96 | Товар #96 | 6 | 19376 |
| 139 | Товар #139 | 5 | 10355 |
| 145 | Товар #145 | 6 | 4397 |

---

#### Запрос 3. Предикаты `BETWEEN` и `IN`
**Назначение:** выбрать товары стоимостью от 5 000 до 15 000 включительно, относящиеся к категориям `5`, `7` или `9`.

```sql
SELECT
   product_id,
   product_name,
   category_id,
   product_price
FROM public.products
WHERE product_price BETWEEN 5000 AND 15000
 AND category_id IN (5, 7, 9);
```

**Фрагмент результата:**

| product_id | product_name | category_id | product_price |
| :--- | :--- | :--- | :--- |
| 6 | Товар #6 | 9 | 7749 |
| 30 | Товар #30 | 7 | 9640 |
| 36 | Товар #36 | 7 | 11556 |
| 53 | Товар #53 | 5 | 5392 |
| 77 | Товар #77 | 7 | 11720 |
| 100 | Товар #100 | 9 | 14081 |
| 102 | Товар #102 | 9 | 8604 |

---

#### Запрос 4. Предикат `ILIKE` (поиск по шаблону без учёта регистра)
**Назначение:** найти товары, название которых начинается с «товар #10» (без учёта регистра символов).

```sql
SELECT
   product_id,
   product_name,
   article,
   product_price
FROM public.products
WHERE product_name ILIKE 'товар #10%';
```

**Фрагмент результата:**

| product_id | product_name | article | product_price |
| :--- | :--- | :--- | :--- |
| 10 | Товар #10 | 100010 | 38341 |
| 100 | Товар #100 | 100100 | 14081 |
| 101 | Товар #101 | 100101 | 1170 |
| 102 | Товар #102 | 100102 | 8604 |
| 103 | Товар #103 | 100103 | 36304 |
| 104 | Товар #104 | 100104 | 31469 |
| 105 | Товар #105 | 100105 | 45578 |

---

#### Запрос 5. Предикат `IS NULL`

**Назначение:** вывести доставки, которым ещё не присвоен трек-номер (неоплаченные заказы).

```sql
SELECT
   delivery_id,
   order_id,
   tracking_number,
   delivery_date
FROM public.delivery
WHERE tracking_number IS NULL;
```

**Фрагмент результата:**

| delivery_id | order_id | tracking_number | delivery_date |
| :--- | :--- | :--- | :--- |
| 1 | 1 | NULL | 2026-08-02 16:24:07.890822+03 |
| 2 | 2 | NULL | 2026-03-30 06:11:48.498443+03 |
| 3 | 3 | NULL | 2026-10-08 00:17:39.726541+03 |
| 4 | 4 | NULL | 2026-09-26 21:26:22.133822+03 |
| 5 | 5 | NULL | 2026-03-30 01:35:45.671583+03 |
| 6 | 6 | NULL | 2026-07-28 08:09:43.666418+03 |
| 8 | 8 | NULL | 2026-11-25 08:11:07.458663+03 |

---

#### Запрос 6. Сортировка по двум столбцам в разных направлениях

**Назначение:** отсортировать товары по возрастанию идентификатора категории, а внутри каждой категории — по убыванию цены (от самых дорогих к самым дешёвым).

```sql
SELECT
   product_id,
   product_name,
   category_id,
   product_price
FROM public.products
ORDER BY category_id ASC, product_price DESC;
```

**Фрагмент результата:**

| product_id | product_name | category_id | product_price |
| :--- | :--- | :--- | :--- |
| 1295 | Товар #1295 | 5 | 50428 |
| 499 | Товар #499 | 5 | 50203 |
| 535 | Товар #535 | 5 | 50145 |
| 1233 | Товар #1233 | 5 | 49833 |
| 995 | Товар #995 | 5 | 49635 |
| 1048 | Товар #1048 | 5 | 49354 |
| 1003 | Товар #1003 | 5 | 49193 |
| 815 | Товар #815 | 5 | 49131 |
| 301 | Товар #301 | 5 | 49063 |

---

#### Запрос 7. Постраничный вывод товаров (`LIMIT` и `OFFSET`)
**Назначение:** реализовать пагинацию каталога товаров по 10 позиций на страницу с фиксированной сортировкой по `product_id`.

```sql
-- Страница 1 (товары 1–10)
SELECT
   product_id,
   product_name,
   article,
   product_price
FROM public.products
ORDER BY product_id
LIMIT 10 OFFSET 0;

-- Страница 2 (товары 11–20)
SELECT
   product_id,
   product_name,
   article,
   product_price
FROM public.products
ORDER BY product_id
LIMIT 10 OFFSET 10;
```

**Фрагмент результата (страница 1):**



| product_id | product_name | article | product_price |
| :--- | :--- | :--- | :--- |
| 1 | Товар #1 | 100001 | 22687 |
| 2 | Товар #2 | 100002 | 39808 |
| 3 | Товар #3 | 100003 | 32332 |
| 4 | Товар #4 | 100004 | 1713 |
| 5 | Товар #5 | 100005 | 2217 |
| 6 | Товар #6 | 100006 | 7749 |
| 7 | Товар #7 | 100007 | 18245 |
| 8 | Товар #8 | 100008 | 41306 |
| 9 | Товар #9 | 100009 | 26933 |
| 10 | Товар #10 | 100010 | 38341 |

**Фрагмент результата (страница 2):**



| product_id | product_name | article | product_price |
| :--- | :--- | :--- | :--- |
| 11 | Товар #11 | 100011 | 25633 |
| 12 | Товар #12 | 100012 | 48089 |
| 13 | Товар #13 | 100013 | 2739 |
| 14 | Товар #14 | 100014 | 22207 |
| 15 | Товар #15 | 100015 | 27043 |
| 16 | Товар #16 | 100016 | 986 |
| 17 | Товар #17 | 100017 | 38019 |
| 18 | Товар #18 | 100018 | 19422 |
| 19 | Товар #19 | 100019 | 5527 |
| 20 | Товар #20 | 100020 | 49592 |

---

### 3. Порядок запуска

1. Выполнить `marketplace_BD.sql` для создания (или пересоздания) схемы базы данных.
2. Выполнить `inserts.sql` для наполнения таблиц тестовыми данными.
3. Выполнить запросы из `selects_N.sql` для проверки выборок и фильтрации.