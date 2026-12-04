{% macro reset_target() %}

    {% call statement('clear_target', fetch_result=False) %}

        DELETE FROM dbt_poc.dev.target_sales

    {% endcall %}

    {% call statement('insert_baseline', fetch_result=False) %}

        INSERT INTO dbt_poc.dev.target_sales
        (
            customer_id,
            total_sales,
            last_updated_by,
            load_timestamp
        )

        SELECT
            101,
            CAST(500.00 AS DECIMAL(18,2)),
            'BASELINE',
            CURRENT_TIMESTAMP()

        UNION ALL

        SELECT
            102,
            CAST(700.00 AS DECIMAL(18,2)),
            'BASELINE',
            CURRENT_TIMESTAMP()

    {% endcall %}

{% endmacro %}