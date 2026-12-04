{% macro load_weekly(scenario) %}

    {% if scenario == 's1' or scenario == 's6' or scenario == 's7' %}

        -- APPEND
        {% call statement('weekly_append', fetch_result=False) %}

            INSERT INTO dbt_poc.dev.target_sales
            (
                customer_id,
                total_sales,
                last_updated_by,
                load_timestamp
            )

            SELECT
                customer_id,
                total_sales,
                'WEEKLY',
                CURRENT_TIMESTAMP()

            FROM (
                {{ weekly_transformation() }}
            ) weekly_data

        {% endcall %}


    {% elif scenario == 's2' or scenario == 's3' %}

        -- UPDATE ONLY
        {% call statement('weekly_update', fetch_result=False) %}

            MERGE INTO dbt_poc.dev.target_sales AS t

            USING (
                {{ weekly_transformation() }}
            ) AS s

            ON t.customer_id = s.customer_id

            WHEN MATCHED THEN UPDATE SET
                t.total_sales = s.total_sales,
                t.last_updated_by = 'WEEKLY',
                t.load_timestamp = CURRENT_TIMESTAMP()

        {% endcall %}


    {% elif scenario == 's4' or scenario == 's5' %}

        -- MERGE / UPSERT
        {% call statement('weekly_merge', fetch_result=False) %}

            MERGE INTO dbt_poc.dev.target_sales AS t

            USING (
                {{ weekly_transformation() }}
            ) AS s

            ON t.customer_id = s.customer_id

            WHEN MATCHED THEN UPDATE SET
                t.total_sales = s.total_sales,
                t.last_updated_by = 'WEEKLY',
                t.load_timestamp = CURRENT_TIMESTAMP()

            WHEN NOT MATCHED THEN INSERT
            (
                customer_id,
                total_sales,
                last_updated_by,
                load_timestamp
            )
            VALUES
            (
                s.customer_id,
                s.total_sales,
                'WEEKLY',
                CURRENT_TIMESTAMP()
            )

        {% endcall %}


    {% else %}

        {{ exceptions.raise_compiler_error(
            "Invalid scenario supplied to load_weekly: " ~ scenario
        ) }}

    {% endif %}

{% endmacro %}