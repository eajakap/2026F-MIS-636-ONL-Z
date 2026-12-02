INSERT INTO supply_contract (contract_no, supplier_id, start_date, end_date,
                             payment_terms, currency_code, contract_status)
SELECT 'LOAD-CTR-' || lpad(n::text, 6, '0'), s.supplier_id,
       DATE '2026-01-01', DATE '2027-12-31',
       (ARRAY['NET30','NET45','NET60'])[1 + (n - 1) % 3], 'USD', 'ACTIVE'
FROM generate_series(1, 1000) AS g(n)
JOIN supplier s ON s.supplier_code = 'LOAD' || lpad(n::text, 6, '0')
ON CONFLICT (contract_no) DO NOTHING;
