INSERT INTO supplier_site (supplier_id, site_no, site_name, site_type, city, country_code)
SELECT s.supplier_id, 1, 'Sample Site ' || n,
       (ARRAY['FAB','ASSEMBLY','TEST','WAREHOUSE','OFFICE'])[1 + (n - 1) % 5],
       (ARRAY['Phoenix','Hsinchu','Icheon','Tokyo','Berlin','Singapore'])[1 + (n - 1) % 6],
       s.hq_country
FROM generate_series(1, 1000) AS g(n)
JOIN supplier s ON s.supplier_code = 'LOAD' || lpad(n::text, 6, '0')
ON CONFLICT (supplier_id, site_no) DO NOTHING;
