CREATE OR REPLACE VIEW public.vw_supplier_monthly_delivery_trend AS
SELECT
    s.supplier_id,
    s.supplier_code,
    s.legal_name,
    s.supplier_type,
    s.hq_country,
    s.risk_rating,
    s.supplier_status,
    DATE_TRUNC('month', gr.received_date)::date AS delivery_month,
    SUM(gr.qty_received) AS units_received,
    SUM(
        CASE
            WHEN gr.received_date <= pl.promised_date
            THEN gr.qty_received
            ELSE 0
        END
    ) AS units_on_time,
    SUM(gr.qty_rejected) AS units_rejected,
    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN gr.received_date <= pl.promised_date
                THEN gr.qty_received
                ELSE 0
            END
        )
        / NULLIF(SUM(gr.qty_received), 0),
        1
    ) AS on_time_pct,
    ROUND(
        100.0 * SUM(gr.qty_rejected) / NULLIF(SUM(gr.qty_received), 0),
        2
    ) AS reject_pct
FROM public.goods_receipt gr
JOIN public.po_line pl
    ON pl.po_id = gr.po_id
   AND pl.line_no = gr.line_no
JOIN public.purchase_order po
    ON po.po_id = pl.po_id
JOIN public.supplier s
    ON s.supplier_id = po.supplier_id
WHERE po.po_number LIKE 'TR-%'
GROUP BY
    s.supplier_id,
    s.supplier_code,
    s.legal_name,
    s.supplier_type,
    s.hq_country,
    s.risk_rating,
    s.supplier_status,
    DATE_TRUNC('month', gr.received_date)::date;
