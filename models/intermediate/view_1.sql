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

SELECT
    category,
    gender,
    SUM(quantity) AS total_quantity,
    SUM(gross_amount) AS total_sales
FROM {{ ref('table_1') }}
WHERE category <> 'Fitness'
GROUP BY
    category,
    gender