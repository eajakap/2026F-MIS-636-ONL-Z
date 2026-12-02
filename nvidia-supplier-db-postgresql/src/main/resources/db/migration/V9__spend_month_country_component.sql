CREATE OR REPLACE VIEW public.agg_spend_month_country_component AS
SELECT
    DATE_TRUNC('month', po.order_date)::date AS spend_month,
    ss.country_code,
    c.component_class,
    po.currency_code,
    COUNT(DISTINCT po.po_id) AS po_count,
    SUM(pl.quantity) AS ordered_quantity,
    ROUND(SUM(pl.quantity * pl.unit_price), 2) AS spend_amount
FROM public.purchase_order po
JOIN public.po_line pl
    ON pl.po_id = po.po_id
JOIN public.component c
    ON c.component_id = pl.component_id
JOIN public.supplier_site ss
    ON ss.supplier_id = po.supplier_id
   AND ss.site_no = po.ship_from_site_no
GROUP BY
    DATE_TRUNC('month', po.order_date)::date,
    ss.country_code,
    c.component_class,
    po.currency_code;
