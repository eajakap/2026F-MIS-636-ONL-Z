INSERT INTO component (part_number, component_name, component_class, unit_of_measure, is_critical)
SELECT 'LOAD-PART-' || lpad(n::text, 6, '0'), 'Sample Component ' || n,
       (ARRAY['WAFER','MEMORY','SUBSTRATE','PACKAGING','PASSIVE','BOARD','OTHER'])[1 + (n - 1) % 7],
       'EA', n % 3 = 0
FROM generate_series(1, 1000) AS g(n)
ON CONFLICT (part_number) DO NOTHING;
