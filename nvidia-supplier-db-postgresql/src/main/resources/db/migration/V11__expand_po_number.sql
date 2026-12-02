DO $$
DECLARE
    view_oid OID := to_regclass('public.vw_supplier_monthly_delivery_trend');
    view_definition TEXT;
BEGIN
    IF view_oid IS NOT NULL THEN
        IF EXISTS (
            SELECT 1 FROM pg_class
            WHERE oid = view_oid
              AND (relkind <> 'v' OR relowner <> (SELECT oid FROM pg_roles WHERE rolname = current_user)
                   OR relacl IS NOT NULL OR reloptions IS NOT NULL
                   OR obj_description(oid, 'pg_class') IS NOT NULL)
        ) OR EXISTS (
            SELECT 1 FROM pg_attribute
            WHERE attrelid = view_oid AND attnum > 0
              AND (attacl IS NOT NULL OR atthasdef
                   OR col_description(attrelid, attnum) IS NOT NULL)
        ) OR EXISTS (
            SELECT 1 FROM pg_trigger WHERE tgrelid = view_oid AND NOT tgisinternal
        ) OR EXISTS (
            SELECT 1 FROM pg_rewrite WHERE ev_class = view_oid AND rulename <> '_RETURN'
        ) THEN
            RAISE EXCEPTION 'Cannot safely recreate vw_supplier_monthly_delivery_trend: review its metadata, triggers, and rules before migrating';
        END IF;
        view_definition := pg_get_viewdef(view_oid, true);
        DROP VIEW public.vw_supplier_monthly_delivery_trend;
    END IF;

    ALTER TABLE public.purchase_order
        ALTER COLUMN po_number TYPE VARCHAR(32);

    IF view_definition IS NOT NULL THEN
        EXECUTE 'CREATE VIEW public.vw_supplier_monthly_delivery_trend AS ' || view_definition;
    END IF;
END
$$;
