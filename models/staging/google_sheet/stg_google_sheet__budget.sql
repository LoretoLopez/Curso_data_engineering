{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='_row',
    on_schema_change='append_new_columns'
    ) 
}}

WITH stg_budget_products AS (
    SELECT * 
    FROM {{ source('google_sheet','budget') }}

    {% if is_incremental() %}
        where _fivetran_synced > (select max(_fivetran_synced) from {{ this }})
    {% endif %}
    ),

renamed_casted AS (
    SELECT
          _row
        , month
        , quantity 
        , product_id
        , _fivetran_synced
    FROM stg_budget_products
    )

SELECT * FROM renamed_casted