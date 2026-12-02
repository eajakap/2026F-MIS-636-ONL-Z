CREATE OR REPLACE VIEW vw_supplier_delivery_quality AS
SELECT s.supplier_code, s.legal_name,
 COALESCE(SUM(gr.qty_received),0) AS units_received,
 ROUND(100.0*SUM(CASE WHEN gr.received_date<=pl.promised_date THEN gr.qty_received ELSE 0 END)/NULLIF(SUM(gr.qty_received),0),1) AS on_time_pct,
 ROUND(100.0*SUM(gr.qty_rejected)/NULLIF(SUM(gr.qty_received),0),2) AS reject_pct
FROM supplier s LEFT JOIN purchase_order po ON po.supplier_id=s.supplier_id
LEFT JOIN po_line pl ON pl.po_id=po.po_id
LEFT JOIN goods_receipt gr ON gr.po_id=pl.po_id AND gr.line_no=pl.line_no
GROUP BY s.supplier_id,s.supplier_code,s.legal_name;

CREATE OR REPLACE VIEW vw_single_source_critical_component AS
SELECT c.part_number,c.component_name,COUNT(DISTINCT sc.supplier_id) AS active_suppliers,MIN(s.legal_name) AS sole_supplier
FROM component c JOIN contract_item ci ON ci.component_id=c.component_id
JOIN supply_contract sc ON sc.contract_id=ci.contract_id JOIN supplier s ON s.supplier_id=sc.supplier_id
WHERE c.is_critical AND sc.contract_status='ACTIVE' AND s.supplier_status IN ('APPROVED','PROBATION')
GROUP BY c.component_id,c.part_number,c.component_name HAVING COUNT(DISTINCT sc.supplier_id)=1;
