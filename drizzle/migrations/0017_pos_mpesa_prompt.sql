CREATE OR REPLACE FUNCTION public.create_pos_mpesa_order(
  _items jsonb,
  _phone text,
  _customer_name text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  _item jsonb;
  _prod public.products%ROWTYPE;
  _combo public.combos%ROWTYPE;
  _variant jsonb;
  _name text;
  _variant_label text;
  _unit_price int;
  _qty int;
  _total int := 0;
  _order_id uuid;
  _code text;
  _customer_id uuid;
  _phone_clean text;
  _cust_name text;
BEGIN
  IF NOT public.has_role(auth.uid(), 'admin') THEN
    RAISE EXCEPTION 'Not authorised';
  END IF;
  IF _items IS NULL OR jsonb_typeof(_items) <> 'array' OR jsonb_array_length(_items) = 0 THEN
    RAISE EXCEPTION 'Sale is empty';
  END IF;

  _code := 'UBP' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 5));
  _phone_clean := nullif(regexp_replace(coalesce(_phone, ''), '[^0-9+]', '', 'g'), '');
  IF _phone_clean IS NULL OR _phone_clean !~ '^0[17][0-9]{8}$' THEN
    RAISE EXCEPTION 'Enter a valid Safaricom number';
  END IF;
  _cust_name := coalesce(nullif(trim(coalesce(_customer_name, '')), ''), 'Walk-in');

  INSERT INTO public.orders (code, customer_name, phone, fulfillment, payment, payment_status, status, payment_ref, total, source)
  VALUES (_code, _cust_name, _phone_clean, 'pickup', 'mpesa', 'pending', 'Received', NULL, 0, 'pos')
  RETURNING id INTO _order_id;

  IF _phone_clean IS NOT NULL AND length(_phone_clean) >= 9 THEN
    SELECT id INTO _customer_id FROM public.customers WHERE phone = _phone_clean LIMIT 1;
    IF _customer_id IS NULL THEN
      INSERT INTO public.customers (name, phone) VALUES (_cust_name, _phone_clean) RETURNING id INTO _customer_id;
    END IF;
    UPDATE public.orders SET customer_id = _customer_id WHERE id = _order_id;
  END IF;

  FOR _item IN SELECT * FROM jsonb_array_elements(_items) LOOP
    _qty := greatest(1, least(50, coalesce((_item->>'qty')::int, 1)));
    _variant_label := nullif(trim(coalesce(_item->>'variant', '')), '');
    IF _item->>'item_type' = 'combo' THEN
      SELECT * INTO _combo FROM public.combos WHERE id = (_item->>'item_id')::uuid AND available FOR UPDATE;
      IF NOT FOUND THEN RAISE EXCEPTION 'Combo not available'; END IF;
      _name := _combo.name; _unit_price := _combo.price; _variant_label := NULL;
    ELSE
      SELECT * INTO _prod FROM public.products WHERE id = (_item->>'item_id')::uuid AND available FOR UPDATE;
      IF NOT FOUND THEN RAISE EXCEPTION 'Product not available'; END IF;
      _name := _prod.name;
      IF _prod.variants IS NOT NULL AND jsonb_array_length(_prod.variants) > 0 THEN
        IF _variant_label IS NULL THEN RAISE EXCEPTION 'Choose a size for %', _prod.name; END IF;
        SELECT v INTO _variant FROM jsonb_array_elements(_prod.variants) v WHERE v->>'label' = _variant_label;
        IF _variant IS NULL THEN RAISE EXCEPTION 'Invalid size % for %', _variant_label, _prod.name; END IF;
        _unit_price := (_variant->>'price')::int;
      ELSE
        _unit_price := _prod.price; _variant_label := NULL;
      END IF;
    END IF;
    INSERT INTO public.order_items (order_id, item_type, item_id, name, variant, unit_price, qty, line_total)
    VALUES (_order_id, coalesce(_item->>'item_type', 'product'), (_item->>'item_id')::uuid, _name, _variant_label, _unit_price, _qty, _unit_price * _qty);
    _total := _total + _unit_price * _qty;
  END LOOP;

  UPDATE public.orders SET total = _total WHERE id = _order_id;

  RETURN jsonb_build_object('order_id', _order_id, 'code', _code, 'total', _total);
END;
$$;

REVOKE ALL ON FUNCTION public.create_pos_mpesa_order(jsonb, text, text) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.create_pos_mpesa_order(jsonb, text, text) TO authenticated;

-- A POS order completes when M-Pesa confirms it, and is cancelled if the payment fails.
-- Named "aa_" so it runs before the order-number and stock triggers.
CREATE OR REPLACE FUNCTION public.pos_settle_mpesa() RETURNS trigger LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
  IF NEW.source = 'pos' AND OLD.payment_status = 'pending' THEN
    IF NEW.payment_status = 'paid' THEN NEW.status := 'Completed';
    ELSIF NEW.payment_status = 'failed' THEN NEW.status := 'Cancelled';
    END IF;
  END IF;
  RETURN NEW;
END $$;
CREATE OR REPLACE TRIGGER aa_pos_settle_mpesa BEFORE UPDATE ON public.orders FOR EACH ROW EXECUTE FUNCTION public.pos_settle_mpesa();
