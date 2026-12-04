{{
    config(
        materialized = 'table',
        file_format = 'delta'
    )
}}

-- Table 2 (mart): downstream model reading View 1 via ref().
-- Materialized as a Delta table: it stores a point-in-time snapshot of the
-- view output at the moment Table 2 is (re)built. Between rebuilds it does
-- NOT automatically follow changes to the underlying data or view logic.

select
    category,
    gender,
    total_quantity,
    cast(total_sales as decimal(18, 2)) as total_sales
from {{ ref('view_1') }}
