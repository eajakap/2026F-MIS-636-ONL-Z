INSERT INTO supplier(supplier_code,legal_name,supplier_type,hq_country,risk_rating,supplier_status,onboarded_date) VALUES
('FND001','Atlas Foundry Ltd','FOUNDRY','TW','MEDIUM','APPROVED','2021-02-01'),
('MEM001','BluePeak Memory Co','MEMORY','KR','LOW','APPROVED','2022-04-15'),
('MEM002','Canyon Memory Inc','MEMORY','US','LOW','PROBATION','2023-08-20'),
('PKG001','Delta Packaging LLC','PACKAGING','US','HIGH','SUSPENDED','2020-05-10');
INSERT INTO supplier_site VALUES
(1,1,'Hsinchu Fab','FAB','Hsinchu','TW'),(1,2,'Arizona Fab','FAB','Phoenix','US'),
(2,1,'Icheon Memory Plant','FAB','Icheon','KR'),(3,1,'Idaho Memory Plant','FAB','Boise','US'),
(4,1,'Austin Packaging','ASSEMBLY','Austin','US');
INSERT INTO supplier_contact VALUES
(1,1,'Jordan Lee','Account Manager','jordan.lee@example.test',NULL,TRUE),
(2,1,'Taylor Kim','Quality Lead','taylor.kim@example.test',NULL,TRUE);
INSERT INTO capability(capability_code,capability_name,capacity_uom) VALUES
('N4','4nm-class wafer fabrication','wafers/month'),('HBM3E','HBM3E memory production','stacks/month');
INSERT INTO site_capability VALUES
(1,1,1,30000,'2022-01-15'),(1,2,1,10000,'2024-06-01'),(2,1,2,80000,'2023-02-10'),(3,1,2,30000,'2024-03-20');
INSERT INTO component(part_number,component_name,component_class,unit_of_measure,is_critical) VALUES
('GPU-WAFER-N4','4nm GPU wafer','WAFER','EA',TRUE),('HBM3E-STACK','HBM3E memory stack','MEMORY','EA',TRUE),('GPU-SUB-01','GPU substrate','SUBSTRATE','EA',TRUE);
INSERT INTO buyer(employee_no,full_name,email,commodity_team) VALUES
('E1001','Alex Morgan','alex.morgan@example.test','Silicon'),('E1002','Casey Patel','casey.patel@example.test','Memory');
INSERT INTO supply_contract(contract_no,supplier_id,start_date,end_date,payment_terms,currency_code,contract_status) VALUES
('CTR-FND-001',1,'2026-01-01','2027-03-31','NET60','USD','ACTIVE'),
('CTR-MEM-001',2,'2026-01-01','2026-12-31','NET60','USD','ACTIVE'),
('CTR-MEM-002',3,'2026-02-01','2027-01-31','NET45','USD','ACTIVE');
INSERT INTO contract_item VALUES
(1,1,9500.0000,90,10),(2,2,450.0000,60,100),(3,2,460.0000,65,100);
INSERT INTO purchase_order(po_number,supplier_id,ship_from_site_no,contract_id,buyer_id,order_date,currency_code,po_status) VALUES
('PO-10001',1,1,1,1,'2026-07-01','USD','PARTIAL'),('PO-10002',2,1,2,2,'2026-08-01','USD','RECEIVED');
INSERT INTO po_line VALUES
(1,1,1,100,9600.0000,'2026-09-15'),(2,1,2,1000,455.0000,'2026-09-30');
INSERT INTO goods_receipt(po_id,line_no,received_date,qty_received,qty_rejected) VALUES
(1,1,'2026-09-16',60,1),(2,1,'2026-09-28',1000,5);
INSERT INTO supplier_audit(supplier_id,site_no,audit_date,audit_type,audit_score,audit_result,auditor_name) VALUES
(1,1,'2026-06-12','QUALITY',92,'PASS','Internal Audit Team'),(2,1,'2026-07-18','PROCESS',88,'PASS','Internal Audit Team');
