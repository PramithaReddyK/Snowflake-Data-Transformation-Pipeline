# dbt + Snowflake Data Transformation Pipeline

A production-style, multi-layer dbt project that transforms raw e-commerce data in Snowflake through staging, intermediate, and mart layers with automated data quality enforcement.

## Architecture

```
Raw (Snowflake tables / seeds)
        │
        ▼
┌─────────────────┐
│    Staging      │  Views — rename, cast, basic filters
│  stg_orders     │
│  stg_customers  │
│  stg_products   │
└────────┬────────┘
         │
         ▼
┌──────────────────────┐
│    Intermediate      │  Tables — joins, business logic, aggregations
│  int_orders_enriched │
│  int_customer_orders │
└──────────┬───────────┘
           │
           ▼
┌─────────────────┐
│      Marts      │  Incremental — report-ready, Power BI facing
│  fct_orders     │
│  dim_customers  │
└─────────────────┘
```

## Data Quality Strategy

| Layer        | Mechanism                          | Blocks pipeline? |
|--------------|------------------------------------|------------------|
| Source       | `dbt source freshness`             | Yes (error_after 24h) |
| Staging      | `unique`, `not_null`, `accepted_values`, regex | Yes |
| Marts        | Referential integrity, range checks | Yes |
| Custom tests | `assert_positive_revenue.sql`      | Yes |

Running `dbt test` executes **all** tests before data reaches downstream reports, replacing manual SQL validation.

## Setup

### Prerequisites
- Python 3.8+
- dbt-snowflake: `pip install dbt-snowflake`

### Environment Variables

```bash
export SNOWFLAKE_ACCOUNT=your_account.region
export SNOWFLAKE_USER=your_user
export SNOWFLAKE_PASSWORD=your_password
export SNOWFLAKE_ROLE=TRANSFORMER
export SNOWFLAKE_DATABASE=ANALYTICS
export SNOWFLAKE_WAREHOUSE=COMPUTE_WH
```

### Install dbt packages

```bash
dbt deps
```

### Verify connection

```bash
dbt debug
```

## Running the Pipeline

```bash
# Load seed (product reference data)
dbt seed

# Run all models in DAG order
dbt run

# Run all tests (generic + singular)
dbt test

# Check source data freshness
dbt source freshness

# Full pipeline in one command
dbt build
```

### Incremental vs full-refresh

```bash
# Normal incremental run (only new/changed records)
dbt run --select fct_orders

# Force full rebuild of a model
dbt run --select fct_orders --full-refresh
```

### Selective runs

```bash
# Run only staging layer
dbt run --select staging

# Run a model and all its downstream dependencies
dbt run --select int_orders_enriched+

# Run tests for a specific model
dbt test --select fct_orders
```

## Documentation

```bash
dbt docs generate
dbt docs serve
```

Opens a browser with the full DAG lineage graph and column-level documentation.

## Schema Routing

| Target  | Staging schema   | Intermediate schema        | Marts schema  |
|---------|-----------------|---------------------------|---------------|
| `dev`   | `dev_staging`   | `dev_intermediate`        | `dev_marts`   |
| `prod`  | `staging`       | `intermediate`            | `marts`       |

Controlled by [macros/generate_schema_name.sql](macros/generate_schema_name.sql).

## Project Structure

```
dbt_snowflake_pipeline/
├── dbt_project.yml          # Project config and materialization defaults
├── packages.yml             # dbt-utils, dbt-expectations
├── profiles.yml             # Snowflake connection (gitignored)
├── models/
│   ├── staging/
│   │   ├── sources.yml      # Source freshness config
│   │   ├── schema.yml       # Staging model tests
│   │   ├── stg_orders.sql
│   │   ├── stg_customers.sql
│   │   └── stg_products.sql
│   ├── intermediate/
│   │   ├── int_orders_enriched.sql
│   │   └── int_customer_orders.sql
│   └── marts/
│       ├── schema.yml       # Mart model tests
│       └── core/
│           ├── fct_orders.sql       (incremental)
│           └── dim_customers.sql    (incremental)
├── tests/
│   └── assert_positive_revenue.sql
├── macros/
│   └── generate_schema_name.sql
└── seeds/
    └── raw_products.csv
```
