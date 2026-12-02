# Supplier DB PostgreSQL Maven Project

A Java 17 / Spring Boot Maven project that creates the 13-table Supplier database in PostgreSQL. It includes PostgreSQL constraints, composite foreign keys, PL/pgSQL triggers, sample data, analytics views, Docker Compose, and a small JDBC REST API.

## Start PostgreSQL and the application

Prerequisites: Docker Desktop with Linux containers enabled. Run these commands
from the project directory in PowerShell:

```powershell
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml up --build -d
```

All Compose commands below explicitly select the file under `docker`. The project
name `supplier-db-postgresql` preserves the original stack's volume and network
names; omitting it after moving the file can select a separate project named
`docker` instead.

### Paths required after moving Docker files

Before starting, correct the relocated files:

- In `docker\docker-compose.yaml`, change the initialization mount source from
  `./docker/init` to `./init`, because relative mount paths are resolved from the
  Compose file's directory.
- Replace the app's `build: ..` with a build mapping using `context: ..` and
  `dockerfile: docker/Dockerfile`. The context must include the root `pom.xml` and
  `src`; the Dockerfile path is relative to that context.
- In `docker\Dockerfile`, use `COPY pom.xml .` and `COPY src src`. Docker COPY sources
  are relative to the build context, not the Dockerfile's directory.
- With the project root as the build context, `docker\.dockerignore` is not the
  default ignore file. Rename it to `docker\Dockerfile.dockerignore` to make it
  specific to this Dockerfile, and change its `../target` entry to `target`.

The current Compose configuration initializes PostgreSQL using `docker/init` and
disables Flyway in the app container. PostgreSQL must become healthy before the
application starts. Ports 5432 and 8080 must be available.

Verify:

```powershell
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml ps
curl.exe http://localhost:8080/api/health
curl.exe http://localhost:8080/api/suppliers
curl.exe http://localhost:8080/api/supplier-performance
```

Connect with psql:

```powershell
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml exec postgres psql -U supplier_app -d supplier_db
```

Useful queries:

```sql
\dt
SELECT * FROM vw_supplier_delivery_quality;
SELECT * FROM vw_single_source_critical_component;
SELECT * FROM public.vw_supplier_monthly_delivery ORDER BY supplier_code, delivery_month;
SELECT * FROM public.vw_supplier_latest_audit ORDER BY supplier_code, site_no;
```

`vw_supplier_monthly_delivery` groups receipts by supplier and receipt month,
including supplier attributes, received/on-time/rejected units, and delivery quality
percentages. Suppliers without receipts are not included.

For an existing database initialized without Flyway, apply the new view without
resetting its data:

```powershell
Get-Content -Raw .\docker\init\02_supplier_monthly_delivery.sql | docker exec -i supplier-postgres psql -X -v ON_ERROR_STOP=1 -U supplier_app -d supplier_db
```

This streams the SQL directly without requiring a Windows bind mount or file copy.
Fresh Docker initialization applies this script after `01_supplier_database.sql`.
Flyway-managed databases apply the equivalent `V5` migration on application startup.

## Reset the database

**Warning: this deletes all database data, including manually loaded rows.**
PostgreSQL initialization scripts run only for an empty data volume:

```powershell
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml down -v
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml up --build -d
```

Reload the bulk sample data after resetting if you need approximately 1,000 rows
per table.

## Use Flyway instead of PostgreSQL initialization scripts

Flyway and its PostgreSQL support are already included in `pom.xml`. `docker\Dockerfile`
packages the migrations with the Spring Boot application, so no separate Flyway
container or installation is needed.

To switch the Docker stack to Flyway, edit `docker\docker-compose.yaml` before starting it:

1. Remove the PostgreSQL initialization bind mount (after the path correction above,
   this is `./init:/docker-entrypoint-initdb.d:ro`).
2. Remove the app environment entry `SPRING_FLYWAY_ENABLED: "false"`.
3. Start with an empty database, then run the startup command above.

Spring Boot applies `V1` through `V12` from `src/main/resources/db/migration` before
serving requests and records them in `flyway_schema_history`. Do not use both
initialization methods against the same schema.

If a disposable development database was already initialized using `docker/init`,
use the reset commands above after changing Compose. For a database containing data
you need to keep, back it up and plan a Flyway baseline matching its actual schema;
do not reset it or blindly enable baseline-on-migrate.

To inspect migration history when using Flyway:

```powershell
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml exec postgres psql -U supplier_app -d supplier_db -c "SELECT installed_rank, version, description, success FROM flyway_schema_history ORDER BY installed_rank;"
```

### Flyway configuration and existing migrations

`src/main/resources/application.yml` enables Flyway with
`spring.flyway.enabled: true` and the location `classpath:db/migration`.
Flyway uses the application's datasource (`DB_URL`, `DB_USER`, and `DB_PASSWORD`).
The configured user must have permission to create and alter objects in the target
schema.

| Migration | Purpose |
|-----------|---------|
| `V1__create_supplier_schema.sql` | Create the 13 tables, constraints, and indexes |
| `V2__business_rule_triggers.sql` | Enforce supplier, contract, and receipt rules |
| `V3__sample_data.sql` | Insert the original small sample dataset |
| `V4__analytics_views.sql` | Create supplier analytics views |
| `V5__supplier_monthly_delivery.sql` | Create monthly supplier delivery metrics |
| `V6__supplier_monthly_delivery_trend.sql` | Create monthly metrics for TR-prefixed orders only |
| `V7__supplier_latest_audit.sql` | Create latest audit metrics per supplier site |
| `V8__supplier_detail.sql` | Combine supplier delivery quality and active contract summaries |
| `V9__spend_month_country_component.sql` | Aggregate ordered spend by month, site country, component class, and currency |
| `V10__capacity_country_capability.sql` | Aggregate capability capacity by country and calculate its share |
| `V11__expand_po_number.sql` | Expand purchase-order numbers to 32 characters for executive spend |
| `V12__analytics_indexes.sql` | Index latest audits and receipt lookups by purchase-order line |

At startup, Flyway validates applied versioned migrations and applies pending ones
in version order. Successfully applied versioned migrations are not run again.
Migration failures prevent the Spring Boot application from starting.

### Run Flyway through the local Maven application

After removing the initialization bind mount from Compose, start PostgreSQL with
an empty database (or one already managed by these Flyway migrations), then run:

```powershell
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml up -d postgres
$env:SPRING_FLYWAY_ENABLED = "true"
$env:DB_URL = "jdbc:postgresql://localhost:5432/supplier_db"
$env:DB_USER = "supplier_app"
$env:DB_PASSWORD = "supplier_password"
mvn spring-boot:run
```

Wait for PostgreSQL to be ready before running Maven. This starts the API as well
as running migrations; stop any Docker app container first if it uses port 8080.
The environment settings apply to the current PowerShell session.

The project includes Flyway runtime dependencies, not the Flyway Maven plugin.
Use application startup as shown above; `mvn flyway:migrate`, `mvn flyway:info`,
and `mvn flyway:repair` are not configured by this project.

### Add and apply a new migration

Create a new SQL file in `src/main/resources/db/migration`, for example
`V13__add_supplier_index.sql`. Use a unique increasing version, two underscores
between the version and description, and the `.sql` extension. Do not edit, rename,
or delete migrations that have already been applied.

Apply the new migration by restarting the local Maven application, or rebuild and
recreate the Docker app after enabling Flyway:

```powershell
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml up --build -d app
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml logs --tail 100 app
```

Check `flyway_schema_history` using the query above. A Docker restart alone does
not package new SQL files into the existing image. Bulk scripts in `docker/load`
remain manual and do not run automatically through Flyway.

### Troubleshoot Flyway

- **Non-empty schema without history:** the database may have been initialized by
  `docker/init`. Use an empty disposable database or plan a verified baseline;
  do not baseline blindly, because skipped migrations will not run.
- **Checksum mismatch:** restore the applied migration's original contents and put
  the intended change in a new migration. Do not use repair merely to hide changes.
- **Connection refused or authentication failed:** check PostgreSQL readiness and
  datasource settings. Docker app connections use hostname `postgres`; local Maven
  connections use `localhost`.
- **Migration SQL error:** inspect application logs and the actual database state,
  correct the pending migration, and retry startup. PostgreSQL migrations are
  normally transactional, but non-transactional operations may require explicit
  cleanup. Do not delete history rows or run Flyway clean as a shortcut.

## Load approximately 1,000 rows per table

After the schema and original sample data have been initialized, run the standalone
load scripts from PowerShell in the project directory:

```powershell
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml cp .\docker\load postgres:/tmp/supplier-load
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml exec postgres psql -X -U supplier_app -d supplier_db -f /tmp/supplier-load/load_all.sql
```

The copy uses no Windows bind mount. If PostgreSQL is running locally and `psql`
is installed, use:

```powershell
psql -X -h localhost -U supplier_app -d supplier_db -f .\docker\load\load_all.sql
```

`docker/load` contains one numbered SQL script per table. `load_all.sql` runs them
in foreign-key dependency order, stops on errors, and commits all inserts together.
It adds 1,000 fictional rows to each of the 13 tables (1,002-1,005 total rows with
the original sample data) and prints the final counts. Existing rows are preserved;
rerunning the loaders on unchanged data adds no duplicates. Do not run concurrent
loads or use the reserved `LOAD` identifiers for other data.

The loaders resolve generated IDs through unique codes instead of assuming identity
values. Purchase orders use approved or probationary suppliers, lines reference
contracted components, and receipts stay within ordered quantities. The data includes
varied capacities, prices, audit results, and early/late receipts for analytics.

These scripts are manual loaders, not Flyway migrations. Keep existing versioned
migrations unchanged to preserve their Flyway checksums. To run just one table's
script after copying the directory, use, for example:

```powershell
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml exec postgres psql -X -v ON_ERROR_STOP=1 -U supplier_app -d supplier_db -f /tmp/supplier-load/01_load_supplier.sql
```

Load prerequisites first, following this order. Individual scripts do not wrap
themselves in a transaction.

| Order | Table | Rows after loading original seeds + bulk data |
|-------|-------|-----------------------------------------------|
| 01 | supplier | 1,004 |
| 02 | supplier_site | 1,005 |
| 03 | supplier_contact | 1,002 |
| 04 | capability | 1,002 |
| 05 | site_capability | 1,004 |
| 06 | component | 1,003 |
| 07 | buyer | 1,002 |
| 08 | supply_contract | 1,003 |
| 09 | contract_item | 1,003 |
| 10 | purchase_order | 1,002 |
| 11 | po_line | 1,002 |
| 12 | goods_receipt | 1,002 |
| 13 | supplier_audit | 1,002 |

## Load synthetic monthly Tableau trends

After `load_all.sql`, optionally run `docker\load\load_monthly_trend.sql`.
It creates 21 orders, 21 lines, and 42 receipts for suppliers `LOAD000198`,
`LOAD000398`, and `LOAD000798` across June-December 2026. Each order receives
100 units split into on-time and late receipts.

```powershell
Get-Content -Raw .\docker\load\load_monthly_trend.sql | docker exec -i supplier-postgres psql -X -v ON_ERROR_STOP=1 -U supplier_app -d supplier_db
```

The script commits as one transaction and drops its temporary seed table at commit.
Reruns replace only its 21 reserved `TR-198-YYYYMM`, `TR-398-YYYYMM`, and
`TR-798-YYYYMM` orders and their lines/receipts. Do not use those identifiers for
other orders or run concurrent trend loads. Other sample data is preserved.

To run from IntelliJ's database console, execute the entire SQL file. If the
console is already in an aborted transaction, execute `ROLLBACK;` separately first;
this discards any uncommitted work. Also roll back after a failed console run before
retrying.

The monthly delivery view aggregates all receipts, including existing bulk data.
Its percentages may therefore differ from the trend-only targets in months with
other deliveries. These are fictional coursework trends, not actual performance.

For trend-only metrics, use `public.vw_supplier_monthly_delivery_trend`. It has
the same columns as the monthly delivery view but includes only orders whose
numbers start with `TR-`, excluding the bulk loader's `LOAD-PO-` receipts.

For an existing database initialized without Flyway, install the view manually:

```powershell
Get-Content -Raw .\docker\init\03_supplier_monthly_delivery_trend.sql | docker exec -i supplier-postgres psql -X -v ON_ERROR_STOP=1 -U supplier_app -d supplier_db
```

Fresh Docker initialization runs this script automatically; Flyway-managed
databases receive it through `V6`. The view is empty until trend receipts are loaded.

```sql
SELECT supplier_code, legal_name, delivery_month,
       units_received, units_on_time, on_time_pct, units_rejected, reject_pct
FROM public.vw_supplier_monthly_delivery_trend
ORDER BY supplier_code, delivery_month;
```

## Latest audit per supplier site

`public.vw_supplier_latest_audit` returns the most recent audit for each supplier
site, including supplier and site details. It orders by audit date descending and
uses the highest audit ID to break same-date ties, regardless of audit type.
Sites without audits are excluded.

For an existing database initialized without Flyway, install the view:

```powershell
Get-Content -Raw .\docker\init\04_supplier_latest_audit.sql | docker exec -i supplier-postgres psql -X -v ON_ERROR_STOP=1 -U supplier_app -d supplier_db
```

Fresh Docker initialization runs the script automatically; Flyway-managed databases
apply the equivalent `V7` migration on application startup.

```sql
SELECT supplier_code, legal_name, site_no, site_name,
       audit_date, audit_type, audit_score, audit_result
FROM public.vw_supplier_latest_audit
ORDER BY supplier_code, site_no;
```

## Supplier detail summary

`public.vw_supplier_detail` returns every supplier with delivery-quality metrics,
the number of contracts marked `ACTIVE`, and their earliest end date (`next_expiry`).
Active contracts are selected by status only, without filtering by the current date.
Suppliers without receipts have zero received units and null delivery percentages;
suppliers without active contracts have zero active contracts and a null expiry.
The view requires `public.vw_supplier_delivery_quality`.

For an existing database initialized without Flyway, install the view:

```powershell
Get-Content -Raw .\docker\init\05_supplier_detail.sql | docker exec -i supplier-postgres psql -X -v ON_ERROR_STOP=1 -U supplier_app -d supplier_db
```

Fresh Docker initialization runs the script automatically; Flyway-managed databases
apply the equivalent `V8` migration on application startup.

```sql
SELECT * FROM public.vw_supplier_detail ORDER BY supplier_code;
```

## Monthly spend analytics

`public.agg_spend_month_country_component` aggregates purchase-order lines by
order month, ship-from site country, component class, and currency. It reports
distinct purchase orders, ordered quantity, and quantity multiplied by unit price,
rounded to two decimal places. It includes all order statuses and does not convert
currencies. A purchase order spanning component classes is counted once in each
applicable group, so group-level order counts should not be summed as unique orders.

For an existing database initialized without Flyway, install the view:

```powershell
Get-Content -Raw .\docker\init\06_spend_month_country_component.sql | docker exec -i supplier-postgres psql -X -v ON_ERROR_STOP=1 -U supplier_app -d supplier_db
```

Fresh Docker initialization runs this script automatically; Flyway-managed
databases apply the equivalent `V9` migration on application startup.

```sql
SELECT * FROM public.agg_spend_month_country_component
ORDER BY spend_month, country_code, component_class, currency_code;
```

## Load synthetic executive spend

After initializing the database and running the bulk loaders, optionally load
January-October 2026 coursework spend for Taiwan, Korea, the US, and Japan
(`Other`). The order numbers need up to 24 characters, so `V11` expands
`purchase_order.po_number` to 32 characters. Flyway-managed databases receive
this change at application startup; fresh Docker initialization applies it
automatically. For an existing database initialized without Flyway, apply it first:

```powershell
Get-Content -Raw .\docker\init\08_expand_po_number.sql | docker exec -i supplier-postgres psql -X -v ON_ERROR_STOP=1 -U supplier_app -d supplier_db
```

The schema change temporarily drops and recreates the trend view using its existing
definition in the same transaction. It fails instead of discarding customized view
ownership, grants, options, or comments, and PostgreSQL prevents dropping the view
if other objects depend on it. Resolve such customizations or dependencies before
applying the change.

Then run the loader:

```powershell
Get-Content -Raw .\docker\load\load_executive_spend.sql | docker exec -i supplier-postgres psql -X -v ON_ERROR_STOP=1 -U supplier_app -d supplier_db
```

The script requires the original sample data and `load_all.sql`. It validates
supplier status, site country, component, and buyer before changing data and
resolves IDs by sample codes. It adds 40 USD orders with one line each and no
receipts; quantity multiplied by unit price produces the synthetic spend. It
commits atomically and is not a Flyway migration.

On rerun, the script replaces its 40 reserved `EXEC-SPEND-YYYYMM-REGION` orders
and **deletes their existing lines and receipts**; keep those order numbers
exclusively for this loader. Other similarly prefixed orders are left untouched.
Execute `ROLLBACK;` separately before retrying if a previous run left an IntelliJ
SQL console transaction aborted.

The amounts are synthetic additions, not guaranteed final monthly targets: the
spend view includes other orders and the June-August figures depend on existing
data. `PARTIAL` is the requested synthetic status even though these orders have
no receipts. The view aggregates order values without filtering by status.

## Capacity by country and capability

`public.agg_capacity_country_capability` reports monthly capacity by capability
and supplier-site country, the total across countries for that capability, and
each country's percentage share rounded to one decimal place. The total is repeated
for every country within a capability; don't sum it across those rows. Percentages
may not sum to exactly 100 due to rounding. Capabilities without site capacity are
not included, and `capacity_uom` describes the unit for each capability.

For an existing database initialized without Flyway, install the view:

```powershell
Get-Content -Raw .\docker\init\07_capacity_country_capability.sql | docker exec -i supplier-postgres psql -X -v ON_ERROR_STOP=1 -U supplier_app -d supplier_db
```

Fresh Docker initialization runs the script automatically; Flyway-managed databases
apply the equivalent `V10` migration on application startup.

```sql
SELECT * FROM public.agg_capacity_country_capability
ORDER BY capability_code, country_code;
```

## Analytics indexes

`ix_audit_supplier_site_latest` supports latest-audit lookups by supplier and
site, in the order used by `vw_supplier_latest_audit`. `ix_receipt_po_line`
supports receipt joins and the receipt-quantity trigger's lookup by PO and line.
The existing primary-key and unique indexes already cover several other join keys.

Fresh Docker initialization creates the indexes; Flyway-managed databases apply
`V12` on application startup. For an existing database initialized without Flyway,
apply this script **once**, after checking that neither index name already exists:

```powershell
Get-Content -Raw .\docker\init\09_analytics_indexes.sql | docker exec -i supplier-postgres psql -X -1 -v ON_ERROR_STOP=1 -U supplier_app -d supplier_db
```

Index benefits depend on data size and query filters. PostgreSQL may prefer sequential
scans for small tables or full dashboard aggregates, and indexes add storage and
write overhead. Use `EXPLAIN (ANALYZE, BUFFERS)` to evaluate actual queries.

## Run outside Docker

Requires JDK 17 and Maven. With the default Compose initialization method, start
only PostgreSQL and disable Flyway for the locally running application:

```powershell
docker compose -p supplier-db-postgresql -f .\docker\docker-compose.yaml up -d postgres
$env:SPRING_FLYWAY_ENABLED = "false"
mvn spring-boot:run
```

If you switched Compose to Flyway and removed the initialization bind mount,
remove the local override with `Remove-Item Env:SPRING_FLYWAY_ENABLED -ErrorAction
SilentlyContinue` before running Maven. Flyway will then initialize the empty
database. Local connection defaults are `localhost:5432`, database `supplier_db`,
user `supplier_app`, and password `supplier_password`; override these with
`DB_URL`, `DB_USER`, and `DB_PASSWORD` environment variables.

## Windows Docker bind-mount troubleshooting

If PostgreSQL fails to start with a mount-source error for the E: drive, the
application's dependency error is a consequence of PostgreSQL not starting.
Restart Docker Desktop first. If Settings > Resources > File Sharing is available,
add the project folder and apply the change; WSL 2 setups generally handle Windows
drive sharing automatically.

If the error persists, quit Docker Desktop, run `wsl --shutdown` in PowerShell,
and reopen Docker Desktop. This stops all running WSL distributions but does not
delete their data. Alternatively, switching to Flyway as described above removes
the `docker/init` bind mount entirely. The bulk loaders use `docker compose cp`
and do not require drive sharing.

## Project layout

- `src/main/resources/db/migration`: Flyway migrations used by the Maven application
- `docker/init`: combined PostgreSQL initialization SQL used by the Docker image
- `docker/load`: standalone bulk sample-data loaders, one per table
- `docker\docker-compose.yaml`: PostgreSQL + application services
- `docker\Dockerfile`: multi-stage Maven build
- `docker\.dockerignore`: moved ignore file; see the build-context correction above

## Notes

The sample organizations and contacts are fictional. Passwords in `docker\docker-compose.yaml` are development defaults and should be replaced for non-local environments.
