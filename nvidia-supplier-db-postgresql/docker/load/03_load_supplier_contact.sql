INSERT INTO supplier_contact (supplier_id, contact_no, full_name, job_role, email, phone, is_primary)
SELECT s.supplier_id, 1, 'Sample Contact ' || n,
       (ARRAY['Account Manager','Quality Lead','Sales Representative','Operations Manager'])[1 + (n - 1) % 4],
       'supplier.contact.' || n || '@example.test', NULL, TRUE
FROM generate_series(1, 1000) AS g(n)
JOIN supplier s ON s.supplier_code = 'LOAD' || lpad(n::text, 6, '0')
ON CONFLICT (supplier_id, contact_no) DO NOTHING;
