CREATE OR REPLACE VIEW public.vw_supplier_detail AS
WITH contract_summary AS (
    SELECT
        supplier_id,
        COUNT(*) FILTER (
            WHERE contract_status = 'ACTIVE'
        ) AS active_contracts,
        MIN(end_date) FILTER (
            WHERE contract_status = 'ACTIVE'
        ) AS next_expiry
    FROM public.supply_contract
    GROUP BY supplier_id
)
SELECT
    s.supplier_id,
    s.supplier_code,
    s.legal_name,
    s.supplier_status,
    s.risk_rating,
    COALESCE(dq.units_received, 0) AS units_received,
    dq.on_time_pct,
    dq.reject_pct,
    COALESCE(cs.active_contracts, 0) AS active_contracts,
    cs.next_expiry
FROM public.supplier s
LEFT JOIN public.vw_supplier_delivery_quality dq
    ON dq.supplier_code = s.supplier_code
LEFT JOIN contract_summary cs
    ON cs.supplier_id = s.supplier_id;
