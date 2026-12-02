BEGIN;

-- Synthetic monthly trend data for Tableau coursework only.
-- Remove only a temporary table left by a previous run in this session.
DROP TABLE IF EXISTS pg_temp.trend_seed;
CREATE TEMP TABLE trend_seed (
    supplier_code VARCHAR(10) NOT NULL,
    delivery_month DATE NOT NULL,
    on_time_qty INTEGER NOT NULL CHECK (on_time_qty BETWEEN 1 AND 99),
    rejected_qty INTEGER NOT NULL CHECK (rejected_qty BETWEEN 0 AND 100 - on_time_qty),
    PRIMARY KEY (supplier_code, delivery_month)
) ON COMMIT DROP;

INSERT INTO trend_seed (supplier_code, delivery_month, on_time_qty, rejected_qty)
VALUES
    -- Improving around the 95% target.
    ('LOAD000198', DATE '2026-06-01', 92, 2),
    ('LOAD000198', DATE '2026-07-01', 94, 2),
    ('LOAD000198', DATE '2026-08-01', 96, 1),
    ('LOAD000198', DATE '2026-09-01', 95, 1),
    ('LOAD000198', DATE '2026-10-01', 97, 1),
    ('LOAD000198', DATE '2026-11-01', 96, 1),
    ('LOAD000198', DATE '2026-12-01', 98, 1),
    -- Below target, gradually improving.
    ('LOAD000398', DATE '2026-06-01', 88, 4),
    ('LOAD000398', DATE '2026-07-01', 90, 4),
    ('LOAD000398', DATE '2026-08-01', 93, 3),
    ('LOAD000398', DATE '2026-09-01', 91, 3),
    ('LOAD000398', DATE '2026-10-01', 94, 2),
    ('LOAD000398', DATE '2026-11-01', 95, 2),
    ('LOAD000398', DATE '2026-12-01', 96, 2),
    -- Consistently above target.
    ('LOAD000798', DATE '2026-06-01', 97, 1),
    ('LOAD000798', DATE '2026-07-01', 96, 1),
    ('LOAD000798', DATE '2026-08-01', 98, 1),
    ('LOAD000798', DATE '2026-09-01', 97, 1),
    ('LOAD000798', DATE '2026-10-01', 99, 1),
    ('LOAD000798', DATE '2026-11-01', 98, 1),
    ('LOAD000798', DATE '2026-12-01', 97, 1);

DO $$
BEGIN
    IF (
        SELECT COUNT(*) FROM public.supplier
        WHERE supplier_code IN (SELECT supplier_code FROM trend_seed)
    ) <> 3 THEN
        RAISE EXCEPTION 'One or more trend suppliers could not be found; run load_all.sql first';
    END IF;

    IF EXISTS (
        SELECT 1 FROM public.supplier
        WHERE supplier_code IN (SELECT supplier_code FROM trend_seed)
          AND supplier_status NOT IN ('APPROVED', 'PROBATION')
    ) THEN
        RAISE EXCEPTION 'Trend suppliers must have APPROVED or PROBATION status';
    END IF;

    IF EXISTS (
        SELECT 1 FROM public.supplier s
        WHERE s.supplier_code IN (SELECT supplier_code FROM trend_seed)
          AND NOT EXISTS (
              SELECT 1 FROM public.supplier_site ss WHERE ss.supplier_id = s.supplier_id
          )
    ) THEN
        RAISE EXCEPTION 'Each trend supplier must have at least one supplier site';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.buyer) THEN
        RAISE EXCEPTION 'At least one buyer is required';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM public.component) THEN
        RAISE EXCEPTION 'At least one component is required';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM trend_seed ts
        JOIN public.purchase_order po
          ON po.po_number = 'TR-' || RIGHT(ts.supplier_code, 3)
                            || '-' || TO_CHAR(ts.delivery_month, 'YYYYMM')
        JOIN public.supplier s ON s.supplier_id = po.supplier_id
        WHERE s.supplier_code <> ts.supplier_code
    ) THEN
        RAISE EXCEPTION 'A reserved trend order number belongs to another supplier';
    END IF;
END
$$;

-- Reserve these exact order numbers; leave other TR-prefixed orders untouched.
DELETE FROM public.goods_receipt gr
USING public.purchase_order po, trend_seed ts
WHERE gr.po_id = po.po_id
  AND po.po_number = 'TR-' || RIGHT(ts.supplier_code, 3)
                      || '-' || TO_CHAR(ts.delivery_month, 'YYYYMM');

DELETE FROM public.purchase_order po
USING trend_seed ts
WHERE po.po_number = 'TR-' || RIGHT(ts.supplier_code, 3)
                      || '-' || TO_CHAR(ts.delivery_month, 'YYYYMM');

INSERT INTO public.purchase_order (
    po_number, supplier_id, ship_from_site_no, contract_id,
    buyer_id, order_date, currency_code, po_status
)
SELECT 'TR-' || RIGHT(ts.supplier_code, 3) || '-' || TO_CHAR(ts.delivery_month, 'YYYYMM'),
       s.supplier_id,
       (SELECT MIN(ss.site_no) FROM public.supplier_site ss WHERE ss.supplier_id = s.supplier_id),
       NULL, (SELECT MIN(buyer_id) FROM public.buyer),
       ts.delivery_month - 10, 'USD', 'RECEIVED'
FROM trend_seed ts
JOIN public.supplier s ON s.supplier_code = ts.supplier_code;

INSERT INTO public.po_line (
    po_id, line_no, component_id, quantity, unit_price, promised_date
)
SELECT po.po_id, 1, (SELECT MIN(component_id) FROM public.component),
       100, 100.0000, ts.delivery_month + 14
FROM trend_seed ts
JOIN public.purchase_order po
  ON po.po_number = 'TR-' || RIGHT(ts.supplier_code, 3)
                    || '-' || TO_CHAR(ts.delivery_month, 'YYYYMM');

-- On-time receipt: two days before the promised date.
INSERT INTO public.goods_receipt (
    po_id, line_no, received_date, qty_received, qty_rejected
)
SELECT po.po_id, 1, ts.delivery_month + 12, ts.on_time_qty, 0
FROM trend_seed ts
JOIN public.purchase_order po
  ON po.po_number = 'TR-' || RIGHT(ts.supplier_code, 3)
                    || '-' || TO_CHAR(ts.delivery_month, 'YYYYMM');

-- Late receipt: six days after the promised date, still in the same month.
INSERT INTO public.goods_receipt (
    po_id, line_no, received_date, qty_received, qty_rejected
)
SELECT po.po_id, 1, ts.delivery_month + 20, 100 - ts.on_time_qty, ts.rejected_qty
FROM trend_seed ts
JOIN public.purchase_order po
  ON po.po_number = 'TR-' || RIGHT(ts.supplier_code, 3)
                    || '-' || TO_CHAR(ts.delivery_month, 'YYYYMM');

COMMIT;
