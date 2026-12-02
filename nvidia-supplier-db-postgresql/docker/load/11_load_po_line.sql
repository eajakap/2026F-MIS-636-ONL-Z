INSERT INTO po_line (po_id, line_no, component_id, quantity, unit_price, promised_date)
SELECT po.po_id, 1, ci.component_id, 200 + (n % 100) * 10,
       ci.unit_price, po.order_date + ci.lead_time_days
FROM generate_series(1, 1000) AS g(n)
JOIN purchase_order po ON po.po_number = 'LOAD-PO-' || lpad(n::text, 6, '0')
JOIN component c ON c.part_number = 'LOAD-PART-' || lpad(n::text, 6, '0')
JOIN contract_item ci ON ci.contract_id = po.contract_id AND ci.component_id = c.component_id
ON CONFLICT (po_id, line_no) DO NOTHING;
