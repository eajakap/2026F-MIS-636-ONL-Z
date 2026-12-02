INSERT INTO buyer (employee_no, full_name, email, commodity_team)
SELECT 'LOAD' || lpad(n::text, 6, '0'), 'Sample Buyer ' || n,
       'buyer.' || n || '@example.test',
       (ARRAY['Silicon','Memory','Packaging','Components','Boards'])[1 + (n - 1) % 5]
FROM generate_series(1, 1000) AS g(n)
ON CONFLICT (employee_no) DO NOTHING;
