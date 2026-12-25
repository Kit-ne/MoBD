# Выполнение лабораторной работы номер 5

Обеспечение согласованности данных и реализация серверной логики (транзакции, функции PL/pgSQL и триггеры) для базы данных маркетплейса.

Используемые файлы:
- `marketplace_BD.sql` — структура БД (ЛР №1);
- `inserts.sql` — тестовые данные (ЛР №2);
- `lab5_setup.sql` — добавление столбца `stock`, таблицы аудита `price_audit_log`, функций и триггеров;
- `demo_1_1.sql` — успешная транзакция (`BEGIN ... COMMIT`);
- `demo_1_2.sql` — транзакция с намеренной ошибкой и откатом (`ROLLBACK`);
- `demo_2_1.sql` — успешный вызов функции `place_order()`;
- `demo_2_2.sql` — вызов `place_order()` при нехватке товара (`RAISE EXCEPTION`);
- `demo_3.sql` — тест функции `get_seller_revenue()`;
- `demo_4.sql` — тест триггера аудита изменения цены;
- `demo_5.sql` — тест триггера пересчёта `orders.finish_price`.

---

### 0. Подготовка схемы (`lab5_setup.sql`)

Для реализации заданий в существующую схему добавлены два объекта (существующие данные из `inserts.sql` остаются совместимыми):
- столбец `public.products.stock integer NOT NULL DEFAULT 100 CHECK (stock >= 0)` — складской остаток товара;
- таблица `public.price_audit_log` — журнал истории изменений цен (`log_id`, `product_id`, `old_price`, `new_price`, `changed_at`, `changed_by`).

Скрипт `lab5_setup.sql` можно безопасно запускать повторно.

---

### 1. Транзакции: `BEGIN` / `COMMIT` и `ROLLBACK`

#### 1.1. Успешный сценарий (`demo_1_1.sql`)
**Назначение:** атомарно создать заказ, добавить позицию в `product_in_order` и списать `2` единицы товара `#1` со склада.

```sql
BEGIN;

INSERT INTO public.orders (order_number, is_paid, order_time, finish_price, user_id)
VALUES ('ORD-TX-OK-1', TRUE, now(), 1, 1);

INSERT INTO public.product_in_order (order_id, product_id, amount, order_price)
SELECT
    currval(pg_get_serial_sequence('public.orders', 'order_id')),
    product_id,
    2,
    product_price
FROM public.products
WHERE product_id = 1;

UPDATE public.products
SET stock = stock - 2
WHERE product_id = 1;

COMMIT;
```

**Результат выполнения:**
- *До транзакции:* 1	"Товар #1"	23187	98
- *После `COMMIT`:*

1304	"ORD-TX-OK-1"	45374	1 

1	"Товар #1"	98

#### 1.2. Сценарий с намеренной ошибкой и откатом (`demo_1_2.sql`)
**Назначение:** показать, что при нарушении ограничения `CHECK (stock >= 0)` на шаге списания остатка команда `ROLLBACK` полностью отменяет создание заказа и его позиции.

```sql
BEGIN;

INSERT INTO public.orders (order_number, is_paid, order_time, finish_price, user_id)
VALUES ('ORD-TX-FAIL-1', FALSE, now(), 1, 1);

INSERT INTO public.product_in_order (order_id, product_id, amount, order_price)
SELECT
    currval(pg_get_serial_sequence('public.orders', 'order_id')),
    product_id,
    500,
    product_price
FROM public.products
WHERE product_id = 1;

UPDATE public.products
SET stock = stock - 500
WHERE product_id = 1;

ROLLBACK;
```

**Результат выполнения:**
- *Ошибка при `UPDATE`:* новая строка в отношении "products" нарушает ограничение-проверку 
- *После `ROLLBACK`:* заказ `ORD-TX-FAIL-1` отсутствует (`0` строк), `stock` товара остался прежним

---

### 2. PL/pgSQL-функция атомарного оформления заказа (`place_order`)

**Реализация** (в `lab5_setup.sql`): функция `public.place_order(p_user_id, p_product_id, p_amount)` проверяет корректность параметров и наличие пользователя/товара, блокирует строку товара (`FOR UPDATE`) от гонок при параллельных покупках и при нехватке остатка вызывает `RAISE EXCEPTION`, откатывая все изменения. При достаточном остатке создаёт запись в `orders`, позицию в `product_in_order`, списывает `stock` и возвращает `order_id`.

#### 2.1. Успешный вызов (`demo_2_1.sql`)
```sql
SELECT public.place_order(2, 2, 3) AS new_order_id;
```

**Результат:** 

Order id:
ORD-2-20261225170038128712

Product stock: 100 -> 97

#### 2.2. Нехватка товара на складе (`demo_2_2.sql`)
```sql
SELECT public.place_order(2, 2, 999);
```

**Результат:** Недостаточно товара на складе (id=2): доступно 91, запрошено 999

---

### 3. Функция расчёта сводного показателя (`get_seller_revenue`)

**Реализация** (в `lab5_setup.sql`): функция `public.get_seller_revenue(p_seller_id, p_from, p_to)` объявляет локальную переменную `v_revenue`, вычисляет через `SELECT ... INTO` выручку продавца по оплаченным заказам за указанный период (при отсутствии продаж возвращает `0`).

**Демонстрация (`demo_3.sql`):**
```sql
SELECT
    s.seller_id,
    u.user_name AS seller_name,
    public.get_seller_revenue(s.seller_id, CURRENT_DATE - 365, CURRENT_DATE) AS revenue_year
FROM public.seller AS s
INNER JOIN public.users AS u
    ON u.user_id = s.user_id
ORDER BY revenue_year DESC;
```

**Результат:**

| seller_id | seller_name | revenue_year |
| :--- | :--- | :--- |
| 5 | max_dronov | 89058519 |
| 3 | egor_bystrov | 86769554 |
| 2 | gleb_orlov | 86001157 |
| 1 | denis_krot | 83457349 |
| 4 | vika_sneg | 80952805 |

---

### 4. Триггер аудита изменения цены (`trg_audit_product_price`)

**Реализация** (в `lab5_setup.sql`): триггер `AFTER UPDATE OF product_price ON public.products FOR EACH ROW` с условием `WHEN (OLD.product_price IS DISTINCT FROM NEW.product_price)` автоматически записывает старую и новую цену, время изменения и пользователя БД в `public.price_audit_log`.

**Демонстрация (`demo_4.sql`):**
```sql
UPDATE public.products
SET product_price = product_price + 500
WHERE product_id = 1;

SELECT *
FROM public.price_audit_log
ORDER BY log_id DESC;
```

**Результат:**

| log_id | product_id | old_price | new_price | changed_at | changed_by |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 2 | 1 | 23187 | 23687 | 2026-12-25 17:04:07.119002+03 | postgres |
| 1 | 1 | 22687 | 23187 | 2026-12-25 16:43:48.22522+03 | postgres |

---

### 5. Триггер поддержки денормализованного поля (`trg_refresh_order_finish_price`)

**Реализация** (в `lab5_setup.sql`): вместо добавления новой таблицы отзывов используется уже существующее в схеме денормализованное поле `public.orders.finish_price`. Триггер `AFTER INSERT OR UPDATE OR DELETE ON public.product_in_order FOR EACH ROW` автоматически пересчитывает `finish_price = SUM(amount * order_price)` для затронутого заказа (если в заказе остаётся хотя бы одна позиция, чтобы не нарушать `CHECK (finish_price > 0)`).

**Демонстрация (`demo_5.sql`):**
```sql
UPDATE public.product_in_order
SET amount = amount + 2
WHERE product_in_order_id = (
    SELECT MIN(product_in_order_id)
    FROM public.product_in_order
    WHERE order_id = 1
)
RETURNING product_in_order_id, order_id, product_id, amount, order_price;

SELECT order_id, order_number, finish_price
FROM public.orders
WHERE order_id = 1;
```

**Результат:**
- *`orders.finish_price` до обновления позиции:* 266569
- *`orders.finish_price` после обновления позиции:* 269069

---

### 6. Обоснование: какую логику держать в БД, а какую — в приложении

| Уровень | Что уместно размещать (на примере маркетплейса) | Почему |
| :--- | :--- | :--- |
| **База данных (СУБД)** | Ограничения целостности (`PK`, `FK`, `UNIQUE`, `CHECK`), атомарное оформление заказа со списанием остатка (`place_order` с `FOR UPDATE`), аудит изменения цен (`trg_audit_product_price`), автопересчёт `orders.finish_price` (`trg_refresh_order_finish_price`), базовые агрегатные функции | Гарантирует согласованность данных независимо от того, какое приложение/скрипт обращается к БД; исключает гонки и частичные обновления; работает максимально близко к данным без лишних пересылок по сети |
| **Приложение (бэкенд)** | Оплата через платёжные шлюзы, интеграция со службами доставки и получение трек-номеров, отправка email/SMS-уведомлений, аутентификация и права доступа, расчёт сложных промоакций и персональных рекомендаций, кэширование и формирование API/UI | Требует внешних сетевых вызовов, проще тестируется и масштабируется горизонтально, не нагружает сервер БД, легче версионируется и не привязывает всю бизнес-логику к конкретной СУБД |

**Итог:** в БД должна находиться логика, неразрывно связанная с целостностью, инвариантами и согласованностью данных (транзакции, ограничения, аудит, денормализованные суммы), а прикладные сценарии, интеграции и пользовательская бизнес-логика — на уровне приложения.

---

### Порядок запуска

1. Выполнить `marketplace_BD.sql` (создание схемы БД).
2. Выполнить `inserts.sql` (наполнение тестовыми данными).
3. Выполнить `lab5_setup.sql` (добавление `stock`, `price_audit_log`, функций и триггеров).
4. По очереди выполнить проверочные скрипты `demo_1_1.sql`, `demo_1_2.sql`, `demo_2_1.sql`, `demo_2_2.sql`, `demo_3.sql`, `demo_4.sql`, `demo_5.sql`.