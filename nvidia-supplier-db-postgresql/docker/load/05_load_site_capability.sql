INSERT INTO site_capability (supplier_id, site_no, capability_id, monthly_capacity, qualified_date)
SELECT ss.supplier_id, ss.site_no, c.capability_id,
       1000 + (n % 100) * 1000, DATE '2024-01-01' + (n % 365)
FROM generate_series(1, 1000) AS g(n)
JOIN supplier s ON s.supplier_code = 'LOAD' || lpad(n::text, 6, '0')
JOIN supplier_site ss ON ss.supplier_id = s.supplier_id AND ss.site_no = 1
JOIN capability c ON c.capability_code = 'LOAD-CAP-' || lpad(n::text, 6, '0')
ON CONFLICT (supplier_id, site_no, capability_id) DO NOTHING;
