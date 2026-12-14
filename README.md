# Online Retail Data Platform

## 1. Project Overview

The Online Retail Data Platform is an end-to-end data engineering project designed to extract, transform, load, and analyse retail transaction data.

The project uses a PostgreSQL source database hosted on Supabase, Python for data extraction and loading, a local PostgreSQL data warehouse, and dbt for data transformation and testing.

The platform transforms raw retail data into structured analytical models that support business reporting and decision-making.

## 2. Project Objectives

The main objectives are to:

- Extract retail data from a PostgreSQL source database.
- Load raw data into a separate PostgreSQL data warehouse.
- Implement full and incremental data loading.
- Use watermarks to track incremental extraction.
- Prevent duplicate records during pipeline reruns.
- Apply data cleaning and transformation using dbt.
- Build a dimensional star schema.
- Perform analytical SQL queries.
- Implement data quality tests.
- Document the pipeline and warehouse architecture.

## 3. Technology Stack

| Technology     | Purpose                            |
| -------------- | ---------------------------------- |
| Python 3.12    | Data extraction and ETL            |
| PostgreSQL     | Source database and data warehouse |
| Supabase       | Hosted source database             |
| SQLAlchemy     | Database connections               |
| Pandas         | Data extraction and processing     |
| Psycopg2       | PostgreSQL connectivity            |
| dbt Core       | Data transformation and testing    |
| dbt-postgres   | PostgreSQL adapter for dbt         |
| Git and GitHub | Version control                    |
| VS Code        | Development environment            |
| pgAdmin        | Database management                |

## 4. Data Architecture

The project follows an Extract, Load, Transform (ELT) architecture.

### Pipeline Flow

1. Extract data from the Supabase PostgreSQL source.
2. Load the extracted records into the local PostgreSQL staging schema.
3. Track incremental extraction using update timestamps and watermarks.
4. Transform staging data using dbt.
5. Build analytical fact and dimension tables.
6. Run data quality tests.
7. Execute SQL queries for business analysis.

### Architecture Components

**Source Database**

The source database contains seven retail tables:

- categories
- customers
- addresses
- products
- orders
- order_items
- payments

**Staging Layer**

The extracted data is stored in the `staging` schema of the local PostgreSQL warehouse.

**Control Layer**

The `control.etl_watermarks` table stores incremental loading information, including:

- Table name
- Last updated timestamp
- Last loaded timestamp
- Number of rows loaded

**Analytics Layer**

The `analytics` schema contains transformed models used for reporting and analysis.

## 5. Python ETL Pipeline

Python was used to implement the extraction and loading process.

### Loading Strategies

Two loading strategies were implemented.

**Full Loading**

Full loading is applied to:

- categories
- products

These tables are truncated and reloaded during execution.

**Incremental Loading**

Incremental loading is applied to:

- addresses
- customers
- orders
- order_items
- payments

The pipeline uses the `updated_at` column to identify records for extraction.

A watermark is maintained for each incrementally loaded table. A one-day lookback window is used to capture recently updated records.

### Additional ETL Features

The pipeline implements:

- Chunked extraction using Pandas.
- Upsert operations using PostgreSQL `ON CONFLICT`.
- Watermark tracking.
- Three retry attempts.
- Retry delays.
- File and console logging.
- Database connection cleanup.

### Running the ETL Pipeline

Activate the Python virtual environment:

```powershell
.\.venv\Scripts\Activate.ps1
```

Run the pipeline from the project root:

```powershell
python src/load_staging.py
```

The pipeline logs are written to:

```text
logs/etl_pipeline.log
```

## 6. dbt Transformation

dbt Core with the PostgreSQL adapter was used to transform the staging data.

### Staging Models

Seven staging models were created:

- stg_addresses
- stg_categories
- stg_customers
- stg_products
- stg_orders
- stg_order_items
- stg_payments

The models apply data cleaning operations such as:

- Trimming unnecessary spaces.
- Standardising text fields.
- Filtering records with missing primary identifiers.
- Selecting relevant columns.

### Dimensional Models

The warehouse includes the following dimension models:

- dim_customer
- dim_product
- dim_date

The fact models include:

- fact_order_items
- fct_payments

The order-item fact model is incremental and uses a delete-and-insert strategy.

### Payment Status Seed

A dbt seed named `payment_status_mapping.csv` was created to map payment statuses into reporting categories and identify successful payments.

## 7. Star Schema Design

The analytical warehouse uses a dimensional modelling approach.

### Dimension Tables

**dim_customer**

Contains customer information and customer surrogate keys.

**dim_product**

Contains product details and category information.

**dim_date**

Contains date attributes, including day, month, quarter, year and weekend indicators.

### Fact Tables

**fact_order_items**

Contains order-item transaction details, including quantity, unit price, discount and calculated revenue measures.

**fct_payments**

Contains payment transaction information and payment success classifications.

## 8. Data Quality and Testing

Data quality was assessed using PostgreSQL validation queries and dbt tests.

The tests cover:

- Unique identifiers.
- Not-null constraints.
- Referential integrity.
- Relationship validation.
- Payment status mapping.
- Duplicate prevention through upsert operations.

The dbt staging and mart tests were executed successfully.

The ETL pipeline was also rerun to verify that existing records were preserved without introducing duplicate identifiers.

## 9. Business Intelligence and SQL Analytics

Five analytical SQL queries were developed.

| SQL File                          | Analysis                                          |
| --------------------------------- | ------------------------------------------------- |
| 01_monthly_revenue.sql            | Monthly revenue and previous-month comparison     |
| 02_top_products_by_category.sql   | Top five products by revenue within each category |
| 03_customer_lifetime_value.sql    | Customer lifetime value and customer segmentation |
| 04_payment_success_rate.sql       | Payment success rate by payment method            |
| 05_new_vs_returning_customers.sql | Monthly new and returning customer analysis       |

These queries provide insights into retail performance, customer behaviour, product revenue and payment performance.

## 10. Project Structure

```text
retail-data-platform/
│
├── .venv/
├── .vscode/
│
├── docs/
│   └── warehouse_erd.md
│
├── logs/
│   └── etl_pipeline.log
│
├── retail_dbt/
│   ├── analyses/
│   ├── macros/
│   ├── models/
│   │   ├── staging/
│   │   └── marts/
│   ├── seeds/
│   ├── snapshots/
│   ├── tests/
│   └── dbt_project.yml
│
├── sql/
│   ├── 01_monthly_revenue.sql
│   ├── 02_top_products_by_category.sql
│   ├── 03_customer_lifetime_value.sql
│   ├── 04_payment_success_rate.sql
│   └── 05_new_vs_returning_customers.sql
│
├── src/
│   ├── config.py
│   ├── db.py
│   ├── test_connection.py
│   ├── inspect_source.py
│   ├── test_watermark.py
│   └── load_staging.py
│
├── tests/
│
├── .env
├── .gitignore
└── README.md
```

## 11. Environment Configuration

Database credentials are stored in a local `.env` file.

The `.env` file must not be committed to GitHub.

Create a `.env.example` file containing the following placeholders:

```env
SOURCE_DB_HOST=
SOURCE_DB_PORT=
SOURCE_DB_NAME=
SOURCE_DB_USER=
SOURCE_DB_PASSWORD=

WAREHOUSE_DB_HOST=
WAREHOUSE_DB_PORT=
WAREHOUSE_DB_NAME=
WAREHOUSE_DB_USER=
WAREHOUSE_DB_PASSWORD=
```

## 12. Running dbt

Navigate into the dbt project:

```powershell
cd retail_dbt
```

Check the database connection:

```powershell
dbt debug
```

Run the dbt models:

```powershell
dbt run
```

Run the tests:

```powershell
dbt test
```

Load the seed:

```powershell
dbt seed
```

Generate documentation:

```powershell
dbt docs generate
```

Serve the documentation:

```powershell
dbt docs serve
```

## 13. Conclusion

The Online Retail Data Platform demonstrates the implementation of a complete data engineering workflow using Python, PostgreSQL and dbt.

The project covers data extraction, incremental loading, warehouse development, dimensional modelling, data quality testing and analytical SQL.

The resulting platform provides a structured foundation for retail business intelligence and analytical reporting.
