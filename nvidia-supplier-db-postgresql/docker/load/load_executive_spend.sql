BEGIN;

-- Synthetic coursework data; the 40 EXEC-SPEND order numbers are reserved.
DROP TABLE IF EXISTS pg_temp.exec_spend_seed;
CREATE TEMP TABLE exec_spend_seed (
    spend_month DATE NOT NULL,
    spend_region VARCHAR(20) NOT NULL,
    supplier_code VARCHAR(10) NOT NULL,
    site_no SMALLINT NOT NULL,
    country_code CHAR(2) NOT NULL,
    part_number VARCHAR(40) NOT NULL,
    spend_millions NUMERIC(10,1) NOT NULL CHECK (spend_millions > 0),
    PRIMARY KEY (spend_month, spend_region)
) ON COMMIT DROP;

INSERT INTO exec_spend_seed (
    spend_month, spend_region, supplier_code, site_no, country_code,
    part_number, spend_millions
)
SELECT v.spend_month, r.spend_region, r.supplier_code, r.site_no, r.country_code,
       r.part_number, v.spend_millions
FROM (VALUES
    (DATE '2026-01-01', 'Taiwan', 270.0), (DATE '2026-01-01', 'Korea', 120.0),
    (DATE '2026-01-01', 'US',      60.0), (DATE '2026-01-01', 'Other',  20.0),
    (DATE '2026-02-01', 'Taiwan', 250.0), (DATE '2026-02-01', 'Korea', 115.0),
    (DATE '2026-02-01', 'US',      60.0), (DATE '2026-02-01', 'Other',  25.0),
    (DATE '2026-03-01', 'Taiwan', 280.0), (DATE '2026-03-01', 'Korea', 120.0),
    (DATE '2026-03-01', 'US',      75.0), (DATE '2026-03-01', 'Other',  25.0),
    (DATE '2026-04-01', 'Taiwan', 280.0), (DATE '2026-04-01', 'Korea', 125.0),
    (DATE '2026-04-01', 'US',      75.0), (DATE '2026-04-01', 'Other',  25.0),
    (DATE '2026-05-01', 'Taiwan', 290.0), (DATE '2026-05-01', 'Korea', 130.0),
    (DATE '2026-05-01', 'US',      80.0), (DATE '2026-05-01', 'Other',  25.0),
    (DATE '2026-06-01', 'Taiwan', 292.0), (DATE '2026-06-01', 'Korea', 136.9),
    (DATE '2026-06-01', 'US',      72.0), (DATE '2026-06-01', 'Other',   6.6),
    (DATE '2026-07-01', 'Taiwan', 286.5), (DATE '2026-07-01', 'Korea', 142.3),
    (DATE '2026-07-01', 'US',      97.2), (DATE '2026-07-01', 'Other',   5.7),
    (DATE '2026-08-01', 'Taiwan', 311.7), (DATE '2026-08-01', 'Korea', 141.2),
    (DATE '2026-08-01', 'US',      91.7), (DATE '2026-08-01', 'Other',   6.4),
    (DATE '2026-09-01', 'Taiwan', 325.0), (DATE '2026-09-01', 'Korea', 160.0),
    (DATE '2026-09-01', 'US',     100.0), (DATE '2026-09-01', 'Other',  30.0),
    (DATE '2026-10-01', 'Taiwan', 370.0), (DATE '2026-10-01', 'Korea', 155.0),
    (DATE '2026-10-01', 'US',     100.0), (DATE '2026-10-01', 'Other',  35.0)
) AS v(spend_month, spend_region, spend_millions)
JOIN (VALUES
    ('Taiwan', 'FND001',     1::smallint, 'TW', 'GPU-WAFER-N4'),
    ('Korea',  'MEM001',     1::smallint, 'KR', 'HBM3E-STACK'),
    ('US',     'FND001',     2::smallint, 'US', 'GPU-SUB-01'),
    ('Other',  'LOAD000004', 1::smallint, 'JP', 'LOAD-PART-000004')
) AS r(spend_region, supplier_code, site_no, country_code, part_number)
    ON r.spend_region = v.spend_region;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'purchase_order'
          AND column_name = 'po_number' AND character_maximum_length < 24
    ) THEN
        RAISE EXCEPTION 'Executive spend requires the expanded po_number column; apply V11 or docker/init/08_expand_po_number.sql first';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.buyer WHERE employee_no = 'E1001') THEN
        RAISE EXCEPTION 'Executive spend requires buyer E1001 from the original sample data';
    END IF;

    IF EXISTS (
        SELECT 1 FROM exec_spend_seed es
        LEFT JOIN public.supplier s ON s.supplier_code = es.supplier_code
        LEFT JOIN public.supplier_site ss
          ON ss.supplier_id = s.supplier_id AND ss.site_no = es.site_no
        LEFT JOIN public.component c ON c.part_number = es.part_number
        WHERE s.supplier_id IS NULL
           OR s.supplier_status NOT IN ('APPROVED', 'PROBATION')
           OR ss.site_no IS NULL OR ss.country_code <> es.country_code
           OR c.component_id IS NULL
    ) THEN
        RAISE EXCEPTION 'Executive spend requires the original and bulk sample suppliers, sites, and components with matching countries and approved suppliers';
    END IF;

    IF EXISTS (
        SELECT 1 FROM exec_spend_seed es
        JOIN public.purchase_order po
          ON po.po_number = 'EXEC-SPEND-' || TO_CHAR(es.spend_month, 'YYYYMM')
                            || '-' || UPPER(es.spend_region)
        JOIN public.supplier s ON s.supplier_code = es.supplier_code
        WHERE po.supplier_id <> s.supplier_id OR po.ship_from_site_no <> es.site_no
    ) THEN
        RAISE EXCEPTION 'A reserved executive spend order belongs to a different supplier or site';
    END IF;
END
$$;

-- Only the 40 generated order numbers are replaced, including their receipts and lines.
DELETE FROM public.goods_receipt gr
USING public.purchase_order po, exec_spend_seed es
WHERE gr.po_id = po.po_id
  AND po.po_number = 'EXEC-SPEND-' || TO_CHAR(es.spend_month, 'YYYYMM')
                     || '-' || UPPER(es.spend_region);

DELETE FROM public.purchase_order po
USING exec_spend_seed es
WHERE po.po_number = 'EXEC-SPEND-' || TO_CHAR(es.spend_month, 'YYYYMM')
                     || '-' || UPPER(es.spend_region);

INSERT INTO public.purchase_order (
    po_number, supplier_id, ship_from_site_no, contract_id, buyer_id,
    order_date, currency_code, po_status
)
SELECT 'EXEC-SPEND-' || TO_CHAR(es.spend_month, 'YYYYMM') || '-' || UPPER(es.spend_region),
       s.supplier_id, es.site_no, NULL, b.buyer_id, es.spend_month + 9, 'USD', 'PARTIAL'
FROM exec_spend_seed es
JOIN public.supplier s ON s.supplier_code = es.supplier_code
JOIN public.buyer b ON b.employee_no = 'E1001';

INSERT INTO public.po_line (
    po_id, line_no, component_id, quantity, unit_price, promised_date
)
SELECT po.po_id, 1, c.component_id, 1000, es.spend_millions * 1000, es.spend_month + 29
FROM exec_spend_seed es
JOIN public.purchase_order po
  ON po.po_number = 'EXEC-SPEND-' || TO_CHAR(es.spend_month, 'YYYYMM')
                    || '-' || UPPER(es.spend_region)
JOIN public.component c ON c.part_number = es.part_number;

COMMIT;
