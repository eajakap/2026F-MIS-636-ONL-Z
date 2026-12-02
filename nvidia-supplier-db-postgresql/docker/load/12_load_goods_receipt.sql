INSERT INTO goods_receipt (po_id, line_no, received_date, qty_received, qty_rejected)
SELECT pl.po_id, pl.line_no, pl.promised_date + ((n % 7) - 3),
       CASE WHEN n % 2 = 0 THEN pl.quantity ELSE pl.quantity / 2 END, n % 6
FROM generate_series(1, 1000) AS g(n)
JOIN purchase_order po ON po.po_number = 'LOAD-PO-' || lpad(n::text, 6, '0')
JOIN po_line pl ON pl.po_id = po.po_id AND pl.line_no = 1
WHERE NOT EXISTS (
    SELECT 1 FROM goods_receipt gr WHERE gr.po_id = pl.po_id AND gr.line_no = pl.line_no
);
