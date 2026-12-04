{{
    config(
        materialized = 'table',
        file_format = 'delta'
    )
}}

-- Table 1 (staging): upstream model.
-- Reads the raw source defined in models/sources/source_sales.yml via source()
-- and adds the derived business calculation gross_amount = quantity * unit_price.
-- Materialized as a Delta table in the Databricks target schema.
--
-- Scenario C modifies this calculation (discount); see README.md, Scenario C.

with source_sales as (

    select
        sale_id,
        product_id,
        product_name,
        category,
        gender,
        quantity,
        unit_price,
        load_date
    from {{ source('sales', 'source_sales') }}

)

select
    sale_id,
    product_id,
    product_name,
    category,
    gender,
    quantity,
    unit_price,
    quantity * unit_price * 0.90 as gross_amount,
    load_date,
    CURRENT_TIMESTAMP() AS dbt_updated_at
from source_sales
