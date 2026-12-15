{{ config(materialized='table') }}

select
    id_produto,
    nome_produto,
    id_categoria,
    preco,
    preco_custo
from {{ ref('stg_products') }}