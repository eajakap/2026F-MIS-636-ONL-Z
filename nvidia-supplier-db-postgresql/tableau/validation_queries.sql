SELECT
    supplier_code,
    legal_name,
    delivery_month,
    units_received,
    units_on_time,
    on_time_pct,
    reject_pct
FROM public.vw_supplier_monthly_delivery
ORDER BY legal_name, delivery_month;

SELECT
    supplier_code,
    legal_name,
    COUNT(*) AS months_with_receipts,
    MIN(delivery_month) AS first_month,
    MAX(delivery_month) AS last_month
FROM public.vw_supplier_monthly_delivery
GROUP BY supplier_code, legal_name
ORDER BY months_with_receipts DESC, legal_name
LIMIT 20;

SELECT
    delivery_month,
    COUNT(DISTINCT supplier_id) AS suppliers,
    SUM(units_received) AS units_received
FROM public.vw_supplier_monthly_delivery
GROUP BY delivery_month
ORDER BY delivery_month;

SELECT
    supplier_id,
    supplier_code,
    legal_name,
    COUNT(DISTINCT delivery_month) AS months_with_receipts,
    MIN(delivery_month) AS first_month,
    MAX(delivery_month) AS last_month,
    SUM(units_received) AS total_units_received
FROM public.vw_supplier_monthly_delivery
GROUP BY
    supplier_id,
    supplier_code,
    legal_name
ORDER BY
    months_with_receipts DESC,
    total_units_received DESC
LIMIT 20;

SELECT
    s.supplier_id,
    s.supplier_code,
    s.legal_name,
    po.po_id,
    po.po_number,
    po.order_date,
    pl.line_no,
    pl.component_id,
    pl.quantity,
    pl.unit_price,
    pl.promised_date,
    COALESCE(SUM(gr.qty_received), 0) AS already_received
FROM public.supplier s
         JOIN public.purchase_order po
              ON po.supplier_id = s.supplier_id
         JOIN public.po_line pl
              ON pl.po_id = po.po_id
         LEFT JOIN public.goods_receipt gr
                   ON gr.po_id = pl.po_id
                       AND gr.line_no = pl.line_no
WHERE s.supplier_code IN (
                          'LOAD000398',
                          'LOAD000798',
                          'LOAD000198'
    )
GROUP BY
    s.supplier_id,
    s.supplier_code,
    s.legal_name,
    po.po_id,
    po.po_number,
    po.order_date,
    pl.line_no,
    pl.component_id,
    pl.quantity,
    pl.unit_price,
    pl.promised_date
ORDER BY
    s.supplier_code,
    po.order_date,
    po.po_id,
    pl.line_no;

SELECT
    supplier_code,
    legal_name,
    COUNT(DISTINCT delivery_month) AS months_with_receipts,
    MIN(delivery_month) AS first_month,
    MAX(delivery_month) AS last_month
FROM public.vw_supplier_monthly_delivery
WHERE supplier_code IN (
                        'LOAD000198',
                        'LOAD000398',
                        'LOAD000798'
    )
GROUP BY supplier_code, legal_name
ORDER BY supplier_code;

ROLLBACK;

SELECT
    supplier_code,
    legal_name,
    delivery_month,
    units_received,
    units_on_time,
    on_time_pct,
    units_rejected,
    reject_pct
FROM public.vw_supplier_monthly_delivery
WHERE supplier_code IN (
                        'LOAD000198',
                        'LOAD000398',
                        'LOAD000798'
    )
ORDER BY supplier_code, delivery_month;

SELECT
    supplier_code,
    legal_name,
    delivery_month,
    units_received,
    units_on_time,
    on_time_pct,
    reject_pct
FROM public.vw_supplier_monthly_delivery_trend
ORDER BY supplier_code, delivery_month;

SELECT
    table_name,
    table_type
FROM information_schema.tables
WHERE table_schema = 'public'
  AND (
    LOWER(table_name) LIKE '%audit%'
        OR LOWER(table_name) LIKE '%site%'
        OR LOWER(table_name) LIKE '%assessment%'
        OR LOWER(table_name) LIKE '%quality%'
    )
ORDER BY table_name;

SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND (
    LOWER(table_name) LIKE '%audit%'
        OR LOWER(table_name) LIKE '%site%'
        OR LOWER(table_name) LIKE '%assessment%'
        OR LOWER(table_name) LIKE '%quality%'
    )
ORDER BY table_name, ordinal_position;


SELECT
    tc.table_name,
    kcu.column_name,
    ccu.table_name  AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints tc
         JOIN information_schema.key_column_usage kcu
              ON tc.constraint_name = kcu.constraint_name
                  AND tc.constraint_schema = kcu.constraint_schema
         JOIN information_schema.constraint_column_usage ccu
              ON ccu.constraint_name = tc.constraint_name
                  AND ccu.constraint_schema = tc.constraint_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.table_schema = 'public'
  AND (
    LOWER(tc.table_name) LIKE '%audit%'
        OR LOWER(tc.table_name) LIKE '%site%'
        OR LOWER(tc.table_name) LIKE '%assessment%'
        OR LOWER(tc.table_name) LIKE '%quality%'
    )
ORDER BY tc.table_name, kcu.column_name;

SELECT
    supplier_code,
    legal_name,
    site_name,
    city,
    country_code,
    audit_date,
    audit_type,
    audit_score,
    audit_result
FROM public.vw_supplier_latest_audit
ORDER BY audit_score DESC, legal_name, site_name
LIMIT 30;

SELECT
    MIN(audit_score) AS minimum_score,
    MAX(audit_score) AS maximum_score,
    ROUND(AVG(audit_score), 1) AS average_score,
    COUNT(*) AS audited_sites
FROM public.vw_supplier_latest_audit;

SELECT
    supplier_code,
    legal_name,
    COUNT(*) AS audited_sites
FROM public.vw_supplier_latest_audit
GROUP BY supplier_code, legal_name
ORDER BY audited_sites DESC, legal_name
LIMIT 20;

SELECT
    site_name,
    legal_name,
    audit_score,
    audit_result,
    audit_date
FROM public.vw_supplier_latest_audit
ORDER BY audit_score ASC, site_name
LIMIT 50;

SELECT DISTINCT ON (audit_score)
    audit_score,
    site_name,
    legal_name,
    audit_result,
    audit_date
FROM public.vw_supplier_latest_audit
ORDER BY audit_score, audit_date DESC, site_name;

SELECT
    audit_result,
    MIN(audit_score) AS min_score,
    MAX(audit_score) AS max_score,
    COUNT(*) AS site_count
FROM public.vw_supplier_latest_audit
GROUP BY audit_result
ORDER BY min_score;

SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND LOWER(table_name) LIKE '%contract%'
ORDER BY table_name, ordinal_position;

SELECT
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'supply_contract'
ORDER BY ordinal_position;

SELECT *
FROM public.supply_contract
ORDER BY 1
LIMIT 10;

SELECT
    kcu.column_name,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints tc
         JOIN information_schema.key_column_usage kcu
              ON tc.constraint_name = kcu.constraint_name
                  AND tc.constraint_schema = kcu.constraint_schema
         JOIN information_schema.constraint_column_usage ccu
              ON ccu.constraint_name = tc.constraint_name
                  AND ccu.constraint_schema = tc.constraint_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.table_schema = 'public'
  AND tc.table_name = 'supply_contract'
ORDER BY kcu.ordinal_position;


SELECT
    contract_status,
    COUNT(*) AS contract_count,
    MIN(start_date) AS earliest_start,
    MAX(end_date) AS latest_end
FROM public.supply_contract
GROUP BY contract_status
ORDER BY contract_status;

SELECT
    contract_id,
    contract_no,
    supplier_id,
    start_date,
    end_date,
    payment_terms,
    currency_code,
    contract_status
FROM public.supply_contract
ORDER BY contract_id
LIMIT 10;

SELECT
    supplier_code,
    legal_name,
    supplier_status,
    risk_rating,
    units_received,
    on_time_pct,
    reject_pct,
    active_contracts,
    next_expiry
FROM public.vw_supplier_detail
ORDER BY legal_name
LIMIT 20;

SELECT
    COUNT(*) AS rows_in_view,
    COUNT(DISTINCT supplier_id) AS distinct_suppliers
FROM public.vw_supplier_detail;

SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN (
                     'purchase_order',
                     'po_line',
                     'component',
                     'supplier',
                     'supplier_site',
                     'site_capability',
                     'capability',
                     'supply_contract'
    )
ORDER BY table_name, ordinal_position;

SELECT
    spend_month,
    country_code,
    component_class,
    currency_code,
    po_count,
    ordered_quantity,
    spend_amount
FROM public.agg_spend_month_country_component
ORDER BY spend_month, country_code, component_class;

SELECT
    currency_code,
    COUNT(*) AS rows,
    ROUND(SUM(spend_amount), 2) AS spend_amount
FROM public.agg_spend_month_country_component
GROUP BY currency_code
ORDER BY spend_amount DESC;

SELECT
    capability_name,
    country_code,
    country_capacity,
    total_capacity,
    capacity_pct
FROM public.agg_capacity_country_capability
ORDER BY capability_name, capacity_pct DESC;

SELECT
    capability_name,
    ROUND(SUM(capacity_pct), 1) AS percentage_total
FROM public.agg_capacity_country_capability
GROUP BY capability_name
ORDER BY capability_name;

SELECT
    spend_month,
    ROUND(SUM(spend_amount) / 1000000.0, 1) AS spend_millions
FROM public.agg_spend_month_country_component
WHERE spend_month >= DATE '2026-01-01'
  AND spend_month <  DATE '2026-11-01'
GROUP BY spend_month
ORDER BY spend_month;

SELECT
    spend_month,
    CASE
        WHEN country_code = 'TW' THEN 'Taiwan'
        WHEN country_code = 'KR' THEN 'Korea'
        WHEN country_code = 'US' THEN 'US'
        ELSE 'Other'
        END AS spend_region,
    ROUND(SUM(spend_amount) / 1000000.0, 1) AS spend_millions
FROM public.agg_spend_month_country_component
WHERE spend_month >= DATE '2026-01-01'
  AND spend_month <  DATE '2026-11-01'
GROUP BY
    spend_month,
    CASE
        WHEN country_code = 'TW' THEN 'Taiwan'
        WHEN country_code = 'KR' THEN 'Korea'
        WHEN country_code = 'US' THEN 'US'
        ELSE 'Other'
        END
ORDER BY spend_month, spend_region;


SELECT
    s.supplier_id,
    s.supplier_code,
    s.legal_name,
    ss.site_no,
    ss.country_code
FROM public.supplier s
         JOIN public.supplier_site ss
              ON ss.supplier_id = s.supplier_id
WHERE ss.country_code IN ('TW', 'KR', 'US')
ORDER BY ss.country_code, s.supplier_id
LIMIT 30;

SELECT
    buyer_id,
    full_name
FROM public.buyer
ORDER BY buyer_id
LIMIT 10;

SELECT
    component_id,
    part_number,
    component_name,
    component_class
FROM public.component
ORDER BY component_id
LIMIT 20;


WITH ranked_sites AS (
    SELECT
        s.supplier_id,
        s.supplier_code,
        s.legal_name,
        ss.site_no,
        ss.country_code,
        CASE
            WHEN ss.country_code = 'TW' THEN 'Taiwan'
            WHEN ss.country_code = 'KR' THEN 'Korea'
            WHEN ss.country_code = 'US' THEN 'US'
            ELSE 'Other'
            END AS spend_region,
        ROW_NUMBER() OVER (
            PARTITION BY
                CASE
                    WHEN ss.country_code = 'TW' THEN 'Taiwan'
                    WHEN ss.country_code = 'KR' THEN 'Korea'
                    WHEN ss.country_code = 'US' THEN 'US'
                    ELSE 'Other'
                    END
            ORDER BY s.supplier_id, ss.site_no
            ) AS rn
    FROM public.supplier s
             JOIN public.supplier_site ss
                  ON ss.supplier_id = s.supplier_id
    WHERE s.supplier_status IN ('APPROVED', 'PROBATION')
)
SELECT
    spend_region,
    supplier_id,
    supplier_code,
    legal_name,
    site_no,
    country_code
FROM ranked_sites
WHERE rn = 1
ORDER BY spend_region;

SELECT
    constraint_name,
    constraint_type
FROM information_schema.table_constraints
WHERE table_schema = 'public'
  AND table_name IN ('purchase_order', 'po_line')
ORDER BY table_name, constraint_type, constraint_name;

SELECT DISTINCT po_status
FROM public.purchase_order
ORDER BY po_status;

SELECT
    spend_month,
    ROUND(SUM(spend_amount) / 1000000.0, 1) AS spend_millions
FROM public.agg_spend_month_country_component
WHERE spend_month >= DATE '2026-01-01'
  AND spend_month <  DATE '2026-11-01'
GROUP BY spend_month
ORDER BY spend_month;

SELECT
    spend_month,
    CASE
        WHEN country_code = 'TW' THEN 'Taiwan'
        WHEN country_code = 'KR' THEN 'Korea'
        WHEN country_code = 'US' THEN 'US'
        ELSE 'Other'
        END AS spend_region,
    ROUND(SUM(spend_amount) / 1000000.0, 1) AS spend_millions
FROM public.agg_spend_month_country_component
WHERE spend_month >= DATE '2026-01-01'
  AND spend_month <  DATE '2026-11-01'
GROUP BY
    spend_month,
    CASE
        WHEN country_code = 'TW' THEN 'Taiwan'
        WHEN country_code = 'KR' THEN 'Korea'
        WHEN country_code = 'US' THEN 'US'
        ELSE 'Other'
        END
ORDER BY spend_month, spend_region;