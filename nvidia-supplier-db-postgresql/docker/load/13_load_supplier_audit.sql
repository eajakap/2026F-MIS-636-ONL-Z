INSERT INTO supplier_audit (supplier_id, site_no, audit_date, audit_type,
                            audit_score, audit_result, auditor_name)
SELECT ss.supplier_id, ss.site_no, DATE '2026-05-01' + (n % 30),
       (ARRAY['QUALITY','SECURITY','ESG','PROCESS'])[1 + (n - 1) % 4],
       50 + n % 51,
       CASE WHEN 50 + n % 51 >= 85 THEN 'PASS'
            WHEN 50 + n % 51 >= 70 THEN 'CONDITIONAL' ELSE 'FAIL' END,
       'Sample Audit Team'
FROM generate_series(1, 1000) AS g(n)
JOIN supplier s ON s.supplier_code = 'LOAD' || lpad(n::text, 6, '0')
JOIN supplier_site ss ON ss.supplier_id = s.supplier_id AND ss.site_no = 1
WHERE NOT EXISTS (
    SELECT 1 FROM supplier_audit sa
    WHERE sa.supplier_id = ss.supplier_id AND sa.site_no = ss.site_no
      AND sa.audit_date = DATE '2026-05-01' + (n % 30)
      AND sa.audit_type = (ARRAY['QUALITY','SECURITY','ESG','PROCESS'])[1 + (n - 1) % 4]
      AND sa.auditor_name = 'Sample Audit Team'
);
