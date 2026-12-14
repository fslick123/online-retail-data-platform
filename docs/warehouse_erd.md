# Online Retail Data Warehouse Star Schema

## 1. Fact Table Grain

One row in fact_order_items represents one product
line in a customer's order.

## 2. Dimension Tables

- dim_customer: Customer information.
- dim_product: Product information.
- dim_date: Calendar information.

## 3. Fact Table

- fact_order_items: Sales transaction information.

## 4. Star Schema Design

```mermaid
erDiagram
    DIM_CUSTOMER ||--o{ FACT_ORDER_ITEMS : has
    DIM_PRODUCT ||--o{ FACT_ORDER_ITEMS : contains
    DIM_DATE ||--o{ FACT_ORDER_ITEMS : records

    DIM_CUSTOMER {
        int customer_key PK
        int customer_id
    }

    DIM_PRODUCT {
        int product_key PK
        int product_id
    }

    DIM_DATE {
        int date_key PK
        date full_date
        int month
        int year
    }

    FACT_ORDER_ITEMS {
        int customer_key FK
        int product_key FK
        int date_key FK
        int order_id
        int quantity
        decimal revenue
    }
```
