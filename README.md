# **Hevo dbt Exercise**

This project demonstrates an end-to-end ELT pipeline that ingests data from PostgreSQL into Snowflake using Hevo, and transforms it into an analytics-ready `customers` model using dbt.

---

## **Architecture Overview**

* **PostgreSQL (GCP VM + Docker)** — Source system
* **Hevo** — Data ingestion using Logical Replication (CDC)
* **Snowflake** — Data warehouse (raw + transformed layers)
* **dbt** — Transformation and data quality testing

This setup simulates a real-world pipeline where operational data is incrementally synced and transformed for analytics use.

---

## **Architecture Diagram**

```
        ┌──────────────────────────────┐
        │ PostgreSQL (GCP VM + Docker) │
        │                              │
        │  raw_customers               │
        │  raw_orders                  │
        │  raw_payments                │
        └──────────────┬───────────────┘
                       │
                       │  (CDC via WAL - Logical Replication)
                       ▼
        ┌──────────────────────────────┐
        │            Hevo              │
        │   (Data Ingestion Pipeline)  │
        └──────────────┬───────────────┘
                       │
                       ▼
        ┌────────────────────────────────────┐
        │            Snowflake               │
        │                                    │
        │  RAW Layer (HEVO_DB.RAW_PUBLIC)    │
        │    - RAW_CUSTOMERS                 │
        │    - RAW_ORDERS                    │
        │    - RAW_PAYMENTS                  │
        │                                    │
        │  TRANSFORMED Layer (HEVO_DB.PUBLIC)│
        │    - CUSTOMERS (dbt model)         │
        └──────────────┬─────────────────────┘
                       │
                       ▼
        ┌──────────────────────────────┐
        │             dbt              │
        │   (Transformations + Tests)  │
        └──────────────────────────────┘
```

**This architecture separates ingestion and transformation layers, enabling scalable, incremental data processing and clean downstream consumption.**

---

## **Data Flow**

1. Data is generated in PostgreSQL tables:

   * `raw_customers`
   * `raw_orders`
   * `raw_payments`

2. Hevo ingests this data into Snowflake using Change Data Capture (CDC):

   * Stored under `HEVO_DB.RAW_PUBLIC`

3. dbt transforms raw data into a clean `customers` model:

   * Stored under `HEVO_DB.PUBLIC`

---

## **Model: `customers`**

The `customers` model provides one row per customer with aggregated metrics:

* Customer details (first name, last name)
* First order date
* Most recent order date
* Total number of orders
* Customer lifetime value (sum of payments)

This model is designed to be directly usable by business teams without additional joins.

---

## **Data Quality Tests**

The following tests are implemented in dbt:

* `unique` on `customer_id`
* `not_null` on:

  * `customer_id`
  * `first_name`
  * `last_name`

These ensure the dataset is reliable for downstream usage.

---

## **How to Run**

1. Configure Snowflake credentials in `~/.dbt/profiles.yml` (kept outside this repository)
2. Run transformations:

   ```bash
   dbt run
   ```
3. Run tests:

   ```bash
   dbt test
   ```

---

## **Validation**

* Raw data can be queried from:
  `HEVO_DB.RAW_PUBLIC`

* Final model is available at:
  `HEVO_DB.PUBLIC.CUSTOMERS`

---

## **Security & Compliance**

* No credentials, API keys, or sensitive configuration details are included in this repository
* All configurations (e.g., Snowflake credentials) are managed externally
* The project follows best practices for secure handling of data pipeline credentials

---

## **Notes**

* Change Data Capture (CDC) ensures only incremental updates are processed
* Raw and transformed layers are separated for scalability and maintainability

---

## **Reflection**

This was a fun build. I got hands-on with parts of this stack during the exercise, and it was great seeing it come together end-to-end.

The focus was not just moving data, but ensuring it’s reliable and usable for downstream teams, with clear separation of concerns across ingestion and transformation layers.


       
