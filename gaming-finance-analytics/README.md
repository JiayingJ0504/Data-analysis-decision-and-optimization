# Gaming finance analytics
**Jiaying Jian · BigQuery · dbt Core · Synthetic data**

A player pays €100 in January and receives two partial refunds in February. What should each month show, and does the payment processor agree with the warehouse?

[Monthly revenue](models/marts/mart_monthly_revenue.sql) · [Settlement exceptions](models/intermediate/int_reconciliation.sql) · [Incremental SQL](models/marts/fct_transactions.sql) · [Tests](tests) · [Demo inputs](examples/demo.sql)

## Worked example

The [fixture](examples/demo.sql) uses illustrative rates of $1.10 per euro at purchase and $1.20 at refund. Expected results for game G1:

| Month | Purchases | Refund events | Gross USD | Refunds USD | Net USD |
|---|---:|---:|---:|---:|---:|
| January 2026 | 1 | 0 | 110 | 0 | 110 |
| February 2026 | 0 | 2 | 0 | 36 | −36 |
| Both months | 1 | 2 | 110 | 36 | **74** |

The €20 and €10 refunds belong to February. Joining each refund to its purchase and then summing purchases would double the original sale. The mart stacks the two event streams with `UNION ALL` and aggregates once per game and calendar month. Net revenue here means completed purchases less refunds, before fees and taxes.

Separately, the processor reports €99 against €100 in the warehouse. The [reconciliation mart](models/marts/mart_finance_reconciliation.sql) flags an amount mismatch of **−€1**. This exception does not overwrite sales. A full outer join preserves missing records on either side. A currency mismatch yields a null difference because unlike currencies cannot be subtracted directly.

## Architecture

```mermaid
flowchart LR
 A[Simulated source tables] --> B[BigQuery finance_raw]
 B --> C[dbt views]
 C --> D[Purchase and refund facts]
 D --> E[Monthly revenue]
 C --> F[Settlement reconciliation]
 E --> G[Finance review]
 F --> G
```

## dbt model dependencies

```mermaid
flowchart TD
 T[stg_transactions] --> X[int_transactions_converted]
 E[stg_exchange_rates] --> X
 E --> Y[int_refunds_converted]
 R[stg_refunds] --> Y
 T --> Y
 X --> P[fct_transactions]
 Y --> Q[fct_refunds]
 P --> M[mart_monthly_revenue]
 Q --> M
 T --> I[int_reconciliation]
 S[stg_settlements] --> I
 I --> F[mart_finance_reconciliation]
```

## Refresh and quality controls

- **Transaction grain.** [Staging](models/staging/stg_transactions.sql) keeps the newest version per transaction ID, breaking timestamp ties by ingestion time. [The fact](models/marts/fct_transactions.sql) merges new IDs and strictly newer updates. It partitions by transaction date and clusters by game and platform.
- **Late data.** The default incremental scan starts three days before the largest stored ingestion timestamp. A backfill selects transaction dates in a half-open interval. The update guard still applies. An FX-only correction with unchanged transaction timestamps requires a full refresh or a revised update rule.
- **Refund grain.** [The refund table](models/marts/fct_refunds.sql) rebuilds at refund ID level. Missing parents or rates are flagged and tested. [Schema tests](models/marts/schema.yml) check keys, required values, accepted statuses and relationships.
- **Reconciliation.** The current join assumes one settlement per transaction. A [guard test](tests/assert_single_settlement_per_transaction.sql) flags violations. Split settlements would need aggregation before comparison.
- **Delivery.** The original project includes Airflow scheduling, backfills and GitHub Actions checks. This portfolio copy contains the modelling layer and synthetic fixture only. Cloud configuration and deployment workflows are excluded.

## Run in a BigQuery sandbox

1. Install dbt Core and dbt-bigquery (1.12.x). Configure a local `gaming_finance` profile with a writable output dataset in the same location as the inputs. Use a dedicated, empty project. BigQuery charges may apply.
2. Run [examples/demo.sql](examples/demo.sql) once in that project using GoogleSQL. The script creates four input tables without replacing existing tables.
3. From the folder containing dbt_project.yml, run:

```sh
dbt debug
dbt build
dbt show --select mart_monthly_revenue
dbt show --select mart_finance_reconciliation
dbt build --select fct_transactions+ --vars '{"backfill_start":"2026-01-01","backfill_end":"2026-02-01"}'
```

Compare the outputs to the expected example above. The deliberately mismatched settlement should remain visible for investigation.

## Applying the approach to retail

For a fashion retailer, I would keep the return event and the original order line separately identifiable. Finance could track refunds processed this month while merchandising could attribute returns to the original sales cohort. I would agree on the exchange-rate date, treatment of discounts and unit of analysis before publishing either measure to a dashboard or an AI assistant.
