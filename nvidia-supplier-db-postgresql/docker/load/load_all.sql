\set ON_ERROR_STOP on
BEGIN;
\ir 01_load_supplier.sql
\ir 02_load_supplier_site.sql
\ir 03_load_supplier_contact.sql
\ir 04_load_capability.sql
\ir 05_load_site_capability.sql
\ir 06_load_component.sql
\ir 07_load_buyer.sql
\ir 08_load_supply_contract.sql
\ir 09_load_contract_item.sql
\ir 10_load_purchase_order.sql
\ir 11_load_po_line.sql
\ir 12_load_goods_receipt.sql
\ir 13_load_supplier_audit.sql
COMMIT;

SELECT 'supplier' AS table_name, COUNT(*) AS total_rows FROM supplier
UNION ALL SELECT 'supplier_site', COUNT(*) FROM supplier_site
UNION ALL SELECT 'supplier_contact', COUNT(*) FROM supplier_contact
UNION ALL SELECT 'capability', COUNT(*) FROM capability
UNION ALL SELECT 'site_capability', COUNT(*) FROM site_capability
UNION ALL SELECT 'component', COUNT(*) FROM component
UNION ALL SELECT 'buyer', COUNT(*) FROM buyer
UNION ALL SELECT 'supply_contract', COUNT(*) FROM supply_contract
UNION ALL SELECT 'contract_item', COUNT(*) FROM contract_item
UNION ALL SELECT 'purchase_order', COUNT(*) FROM purchase_order
UNION ALL SELECT 'po_line', COUNT(*) FROM po_line
UNION ALL SELECT 'goods_receipt', COUNT(*) FROM goods_receipt
UNION ALL SELECT 'supplier_audit', COUNT(*) FROM supplier_audit
ORDER BY table_name;
