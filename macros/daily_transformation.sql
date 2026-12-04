{% macro daily_transformation() %}

    SELECT
        CAST(101 AS INT) AS customer_id,
        CAST(600.00 AS DECIMAL(18,2)) AS total_sales

    UNION ALL

    SELECT
        CAST(103 AS INT),
        CAST(300.00 AS DECIMAL(18,2))

{% endmacro %}