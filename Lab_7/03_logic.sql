BEGIN;

CREATE OR REPLACE FUNCTION public.place_order(
    p_user_id bigint,
    p_product_id bigint,
    p_amount integer
)
RETURNS bigint
LANGUAGE plpgsql
AS $$
DECLARE
    v_order_id bigint;
    v_price integer;
    v_stock integer;
    v_order_number text;
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Количество товара должно быть больше 0 (передано: %)', p_amount;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.users WHERE user_id = p_user_id) THEN
        RAISE EXCEPTION 'Пользователь с id=% не найден', p_user_id;
    END IF;

    SELECT product_price, stock
    INTO v_price, v_stock
    FROM public.products
    WHERE product_id = p_product_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Товар с id=% не найден', p_product_id;
    END IF;

    IF v_stock < p_amount THEN
        RAISE EXCEPTION 'Недостаточно товара на складе (id=%): доступно %, запрошено %',
            p_product_id, v_stock, p_amount;
    END IF;

    v_order_number := 'ORD-' || p_user_id || '-' || to_char(clock_timestamp(), 'YYYYMMDDHH24MISSUS');

    INSERT INTO public.orders (order_number, is_paid, order_time, finish_price, user_id)
    VALUES (v_order_number, FALSE, now(), v_price * p_amount, p_user_id)
    RETURNING order_id INTO v_order_id;

    INSERT INTO public.product_in_order (order_id, product_id, amount, order_price)
    VALUES (v_order_id, p_product_id, p_amount, v_price);

    UPDATE public.products
    SET stock = stock - p_amount
    WHERE product_id = p_product_id;

    RETURN v_order_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_seller_revenue(
    p_seller_id bigint,
    p_from date,
    p_to date
)
RETURNS bigint
LANGUAGE plpgsql
AS $$
DECLARE
    v_revenue bigint;
BEGIN
    SELECT COALESCE(SUM(pio.amount * pio.order_price), 0)
    INTO v_revenue
    FROM public.products AS p
    INNER JOIN public.product_in_order AS pio
        ON pio.product_id = p.product_id
    INNER JOIN public.orders AS o
        ON o.order_id = pio.order_id
    WHERE p.seller_id = p_seller_id
      AND o.is_paid = TRUE
      AND o.order_time::date BETWEEN p_from AND p_to;

    RETURN v_revenue;
END;
$$;

CREATE OR REPLACE FUNCTION public.log_product_price_change()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.price_audit_log (product_id, old_price, new_price)
    VALUES (NEW.product_id, OLD.product_price, NEW.product_price);
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_audit_product_price ON public.products;

CREATE TRIGGER trg_audit_product_price
AFTER UPDATE OF product_price ON public.products
FOR EACH ROW
WHEN (OLD.product_price IS DISTINCT FROM NEW.product_price)
EXECUTE FUNCTION public.log_product_price_change();

CREATE OR REPLACE FUNCTION public.refresh_order_finish_price()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_order_id bigint;
    v_total integer;
BEGIN
    v_order_id := COALESCE(NEW.order_id, OLD.order_id);

    SELECT SUM(amount * order_price)
    INTO v_total
    FROM public.product_in_order
    WHERE order_id = v_order_id;

    IF v_total IS NOT NULL THEN
        UPDATE public.orders
        SET finish_price = v_total
        WHERE order_id = v_order_id;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_refresh_order_finish_price ON public.product_in_order;

CREATE TRIGGER trg_refresh_order_finish_price
AFTER INSERT OR UPDATE OR DELETE ON public.product_in_order
FOR EACH ROW
EXECUTE FUNCTION public.refresh_order_finish_price();

COMMIT;