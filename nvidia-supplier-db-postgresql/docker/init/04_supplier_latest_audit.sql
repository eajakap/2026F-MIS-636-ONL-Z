CREATE OR REPLACE VIEW public.vw_supplier_latest_audit AS
WITH ranked_audits AS (
    SELECT
        sa.audit_id,
        sa.supplier_id,
        sa.site_no,
        sa.audit_date,
        sa.audit_type,
        sa.audit_score,
        sa.audit_result,
        sa.auditor_name,
        ROW_NUMBER() OVER (
            PARTITION BY sa.supplier_id, sa.site_no
            ORDER BY sa.audit_date DESC, sa.audit_id DESC
        ) AS rn
    FROM public.supplier_audit sa
)
SELECT
    s.supplier_id,
    s.supplier_code,
    s.legal_name,
    s.risk_rating,
    s.supplier_status,
    ss.site_no,
    ss.site_name,
    ss.site_type,
    ss.city,
    ss.country_code,
    ra.audit_id,
    ra.audit_date,
    ra.audit_type,
    ra.audit_score,
    ra.audit_result,
    ra.auditor_name
FROM ranked_audits ra
JOIN public.supplier s
    ON s.supplier_id = ra.supplier_id
JOIN public.supplier_site ss
    ON ss.supplier_id = ra.supplier_id
   AND ss.site_no = ra.site_no
WHERE ra.rn = 1;
