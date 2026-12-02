INSERT INTO supplier (supplier_code, legal_name, supplier_type, hq_country,
                      risk_rating, supplier_status, onboarded_date)
SELECT 'LOAD' || lpad(n::text, 6, '0'),
       'Sample Supplier ' || n,
       (ARRAY['FOUNDRY','MEMORY','PACKAGING','TEST','COMPONENT','CONTRACT_MFG'])[1 + (n - 1) % 6],
       (ARRAY['US','TW','KR','JP','DE','SG'])[1 + (n - 1) % 6],
       (ARRAY['LOW','MEDIUM','HIGH'])[1 + (n - 1) % 3],
       CASE WHEN n % 5 = 0 THEN 'PROBATION' ELSE 'APPROVED' END,
       DATE '2021-01-01' + (n % 1000)
FROM generate_series(1, 1000) AS g(n)
ON CONFLICT (supplier_code) DO NOTHING;
