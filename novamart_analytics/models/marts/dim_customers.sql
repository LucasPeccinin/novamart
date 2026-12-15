{{ config(materialized='table') }}

select
    id_cliente,
    nome_cliente,
    email,
    cidade,
    estado
from {{ ref('stg_customers') }}