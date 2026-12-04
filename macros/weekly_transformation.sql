{% macro weekly_transformation() %}

    SELECT
        CAST(101 AS INT) AS customer_id,
        CAST(900.00 AS DECIMAL(18,2)) AS total_sales

    UNION ALL

    SELECT
        CAST(104 AS INT),
        CAST(400.00 AS DECIMAL(18,2))

{% endmacro %}