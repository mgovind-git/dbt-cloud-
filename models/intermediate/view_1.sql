{{
    config(
        materialized = 'view'
    )
}}

-- View 1 (intermediate): aggregation over Table 1, referenced via ref().
-- Materialized as a Databricks SQL view: because a view is dynamic, it always
-- reflects the CURRENT contents of Table 1 without being rebuilt itself.
--
-- Scenario E modifies this aggregation logic; see README.md, Scenario E.

select
    category,
    gender,
    sum(quantity)      as total_quantity,
    sum(gross_amount)  as total_sales
from {{ ref('table_1') }}
group by
    category,
    gender
