CREATE INDEX ix_audit_supplier_site_latest
    ON public.supplier_audit (supplier_id, site_no, audit_date DESC, audit_id DESC);

CREATE INDEX ix_receipt_po_line
    ON public.goods_receipt (po_id, line_no);
