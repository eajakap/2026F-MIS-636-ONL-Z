INSERT INTO contract_item (contract_id, component_id, unit_price, lead_time_days, min_order_qty)
SELECT sc.contract_id, c.component_id,
       (10 + (n % 500) * 0.75)::numeric(12,4), 15 + n % 90, 10 + n % 100
FROM generate_series(1, 1000) AS g(n)
JOIN supply_contract sc ON sc.contract_no = 'LOAD-CTR-' || lpad(n::text, 6, '0')
JOIN component c ON c.part_number = 'LOAD-PART-' || lpad(n::text, 6, '0')
ON CONFLICT (contract_id, component_id) DO NOTHING;
