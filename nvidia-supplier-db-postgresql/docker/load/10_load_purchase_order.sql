INSERT INTO purchase_order (po_number, supplier_id, ship_from_site_no, contract_id,
                            buyer_id, order_date, currency_code, po_status)
SELECT 'LOAD-PO-' || lpad(n::text, 6, '0'), sc.supplier_id, ss.site_no,
       sc.contract_id, b.buyer_id, DATE '2026-06-01' + (n % 90), 'USD',
       CASE WHEN n % 2 = 0 THEN 'RECEIVED' ELSE 'PARTIAL' END
FROM generate_series(1, 1000) AS g(n)
JOIN supply_contract sc ON sc.contract_no = 'LOAD-CTR-' || lpad(n::text, 6, '0')
JOIN supplier_site ss ON ss.supplier_id = sc.supplier_id AND ss.site_no = 1
JOIN buyer b ON b.employee_no = 'LOAD' || lpad(n::text, 6, '0')
ON CONFLICT (po_number) DO NOTHING;
