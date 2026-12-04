{% macro load_daily(scenario) %}

    {% if scenario == 's1' or scenario == 's2' or scenario == 's5' %}

        -- APPEND
        {% call statement('daily_append', fetch_result=False) %}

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
                'DAILY',
                CURRENT_TIMESTAMP()

            FROM (
                {{ daily_transformation() }}
            ) daily_data

        {% endcall %}


    {% elif scenario == 's3' %}

        -- UPDATE ONLY: matching records are updated.
        -- Unmatched records are not inserted.
        {% call statement('daily_update', fetch_result=False) %}

            MERGE INTO dbt_poc.dev.target_sales AS t

            USING (
                {{ daily_transformation() }}
            ) AS s

            ON t.customer_id = s.customer_id

            WHEN MATCHED THEN UPDATE SET
                t.total_sales = s.total_sales,
                t.last_updated_by = 'DAILY',
                t.load_timestamp = CURRENT_TIMESTAMP()

        {% endcall %}


    {% elif scenario == 's4' or scenario == 's7' %}

        {% if scenario == 's4' %}

            -- MERGE / UPSERT
            {% call statement('daily_merge', fetch_result=False) %}

                MERGE INTO dbt_poc.dev.target_sales AS t

                USING (
                    {{ daily_transformation() }}
                ) AS s

                ON t.customer_id = s.customer_id

                WHEN MATCHED THEN UPDATE SET
                    t.total_sales = s.total_sales,
                    t.last_updated_by = 'DAILY',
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
                    'DAILY',
                    CURRENT_TIMESTAMP()
                )

            {% endcall %}

        {% else %}

            -- FULL OVERWRITE
            {% call statement('daily_overwrite', fetch_result=False) %}

                INSERT OVERWRITE TABLE dbt_poc.dev.target_sales

                SELECT
                    customer_id,
                    total_sales,
                    'DAILY',
                    CURRENT_TIMESTAMP()

                FROM (
                    {{ daily_transformation() }}
                ) daily_data

            {% endcall %}

        {% endif %}


    {% elif scenario == 's6' %}

        -- DELETE + INSERT
        {% call statement('daily_delete', fetch_result=False) %}

            DELETE FROM dbt_poc.dev.target_sales

            WHERE customer_id IN (
                SELECT customer_id
                FROM (
                    {{ daily_transformation() }}
                ) daily_data
            )

        {% endcall %}

        {% call statement('daily_insert', fetch_result=False) %}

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
                'DAILY',
                CURRENT_TIMESTAMP()

            FROM (
                {{ daily_transformation() }}
            ) daily_data

        {% endcall %}


    {% else %}

        {{ exceptions.raise_compiler_error(
            "Invalid scenario supplied to load_daily: " ~ scenario
        ) }}

    {% endif %}

{% endmacro %}