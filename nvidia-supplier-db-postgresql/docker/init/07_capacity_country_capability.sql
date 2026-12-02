CREATE OR REPLACE VIEW public.agg_capacity_country_capability AS
WITH capacity_by_country AS (
    SELECT
        c.capability_id,
        c.capability_code,
        c.capability_name,
        c.capacity_uom,
        ss.country_code,
        SUM(sc.monthly_capacity) AS country_capacity
    FROM public.site_capability sc
    JOIN public.supplier_site ss
        ON ss.supplier_id = sc.supplier_id
       AND ss.site_no = sc.site_no
    JOIN public.capability c
        ON c.capability_id = sc.capability_id
    GROUP BY
        c.capability_id,
        c.capability_code,
        c.capability_name,
        c.capacity_uom,
        ss.country_code
)
SELECT
    capability_id,
    capability_code,
    capability_name,
    capacity_uom,
    country_code,
    country_capacity,
    SUM(country_capacity) OVER (
        PARTITION BY capability_id
    ) AS total_capacity,
    ROUND(
        100.0 * country_capacity
        / NULLIF(
            SUM(country_capacity) OVER (
                PARTITION BY capability_id
            ),
            0
        ),
        1
    ) AS capacity_pct
FROM capacity_by_country;
