INSERT INTO capability (capability_code, capability_name, capacity_uom)
SELECT 'LOAD-CAP-' || lpad(n::text, 6, '0'),
       'Sample ' || (ARRAY['Wafer Fabrication','Memory Production','Packaging','Testing'])[1 + (n - 1) % 4] || ' ' || n,
       (ARRAY['wafers/month','stacks/month','units/month','units/month'])[1 + (n - 1) % 4]
FROM generate_series(1, 1000) AS g(n)
ON CONFLICT (capability_code) DO NOTHING;
