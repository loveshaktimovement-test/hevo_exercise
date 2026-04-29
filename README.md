# Hevo dbt Exercise

This project demonstrates a dbt pipeline on Snowflake that transforms raw Hevo-ingested data into a clean `customers` model.

## Models
- **customers** — One row per customer with aggregated order and payment data

## Sources
- `RAW_CUSTOMERS` — customer name data
- `RAW_ORDERS` — order history (joined via `USER_ID`)
- `RAW_PAYMENTS` — payment amounts (joined via `ORDER_ID`)

## Tests
- `unique` and `not_null` on `customer_id`, `first_name`, `last_name`

## Setup
1. Configure `~/.dbt/profiles.yml` with Snowflake credentials
2. Run `dbt run` to build models
3. Run `dbt test` to validate
