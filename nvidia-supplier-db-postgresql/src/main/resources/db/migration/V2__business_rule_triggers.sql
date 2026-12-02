CREATE OR REPLACE FUNCTION check_po_supplier_status() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NOT EXISTS (SELECT 1 FROM supplier WHERE supplier_id=NEW.supplier_id AND supplier_status IN ('APPROVED','PROBATION')) THEN
   RAISE EXCEPTION 'Supplier is not approved for purchase orders';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_po_supplier_status BEFORE INSERT OR UPDATE OF supplier_id ON purchase_order FOR EACH ROW EXECUTE FUNCTION check_po_supplier_status();

CREATE OR REPLACE FUNCTION check_po_line_contract() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE v_contract_id BIGINT;
BEGIN
 SELECT contract_id INTO v_contract_id FROM purchase_order WHERE po_id=NEW.po_id;
 IF v_contract_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM contract_item WHERE contract_id=v_contract_id AND component_id=NEW.component_id) THEN
   RAISE EXCEPTION 'Component is not on the referenced contract';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_po_line_contract BEFORE INSERT OR UPDATE OF po_id, component_id ON po_line FOR EACH ROW EXECUTE FUNCTION check_po_line_contract();

CREATE OR REPLACE FUNCTION check_receipt_limit() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE v_ordered INTEGER; v_received INTEGER;
BEGIN
 SELECT quantity INTO v_ordered FROM po_line WHERE po_id=NEW.po_id AND line_no=NEW.line_no FOR UPDATE;
 SELECT COALESCE(SUM(qty_received),0) INTO v_received FROM goods_receipt
 WHERE po_id=NEW.po_id AND line_no=NEW.line_no AND (TG_OP='INSERT' OR receipt_id<>NEW.receipt_id);
 IF v_received + NEW.qty_received > v_ordered THEN RAISE EXCEPTION 'Receipt exceeds quantity ordered'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_receipt_limit BEFORE INSERT OR UPDATE OF po_id, line_no, qty_received ON goods_receipt FOR EACH ROW EXECUTE FUNCTION check_receipt_limit();
