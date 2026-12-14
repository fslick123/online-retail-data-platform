# DATA QUALITY REPORT

## Online Retail Data Platform

### 1. Introduction

This report documents the data quality measures implemented in the Online Retail Data Platform. The objective is to ensure that extracted retail data is loaded consistently, transformed correctly, and validated before being used for business analysis.

### 2. Source Data

The project extracts data from seven PostgreSQL source tables:

| Source Table | Records Initially Loaded |
| ------------ | -----------------------: |
| Categories   |                        8 |
| Customers    |                      310 |
| Addresses    |                      465 |
| Products     |                       48 |
| Orders       |                    1,500 |
| Order Items  |                    3,651 |
| Payments     |                    1,583 |
| **Total**    |                **7,565** |

### 3. Data Quality Measures

The following measures were implemented:

**a. Uniqueness**

Primary identifiers were validated to ensure that records are uniquely identifiable. PostgreSQL primary keys and dbt unique tests were applied.

**b. Completeness**

Not-null tests were implemented on important identifier columns to ensure that required values are present.

**c. Referential Integrity**

Relationship tests were implemented to validate connections between related tables, including customers, orders, products, order items, addresses, and payments.

**d. Standardization**

Data transformations included:

- Trimming unnecessary spaces from text fields.
- Converting customer email addresses to lowercase.
- Standardizing product SKUs to uppercase.
- Standardizing address types to lowercase.
- Cleaning payment text fields.

**e. Payment Status Validation**

A seed file named `payment_status_mapping.csv` was created to standardize payment reporting categories.

The accepted payment statuses are:

- Successful
- Pending
- Failed
- Refunded

### 4. ETL Data Quality Controls

The Python ETL pipeline implements:

- Incremental extraction using `updated_at`.
- Watermark tracking.
- Chunked data loading.
- Upsert operations to prevent duplicate records.
- Retry handling for failed operations.
- Timestamped logging.
- Full loading for selected reference tables.

### 5. dbt Testing Results

The complete dbt test suite was executed successfully.

| Test Result | Count |
| ----------- | ----: |
| Passed      |    42 |
| Failed      |     0 |
| Warnings    |     0 |
| Skipped     |     0 |
| Total       |    42 |

The tests covered:

- Unique identifiers.
- Not-null constraints.
- Referential relationships.
- Accepted payment-status values.
- Payment reporting fields.
- Fact and dimension key relationships.

### 6. Data Warehouse Validation

The warehouse uses a star schema consisting of:

**Dimension tables**

- `dim_customer`
- `dim_product`
- `dim_date`

**Fact tables**

- `fact_order_items`
- `fct_payments`

The fact models connect transaction data with descriptive dimension data to support analytical queries.

### 7. Conclusion

The project implemented data quality controls at the extraction, loading, and transformation stages.

The successful execution of all 42 dbt tests demonstrates that the configured validation rules passed against the current warehouse data.

These controls improve data consistency, reliability, and suitability for retail business analysis.
