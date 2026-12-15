{{ config(materialized='table') }}

select
    p.id_pedido,
    p.id_cliente,
    p.delivered_at_missing,
    p.id_transportadora,
    pg.paid_at_missing,
    sum(i.margem_item)                                             as margem_bruta_total,
    avg(i.margem_item) filter (where not i.has_negative_margin)    as margem_media_sem_outliers,
    bool_or(i.has_negative_margin)                                 as algum_item_com_margem_negativa,
    bool_or(i.flag_comissao_padrao)                                as algum_item_com_comissao_padrao
from {{ ref('int_pedidos_enriquecidos') }} p
join {{ ref('int_itens_pedido_enriquecido') }} i
    on p.id_pedido = i.id_pedido
left join {{ ref('int_pagamentos_enriquecido') }} pg
    on p.id_pedido = pg.id_pedido
group by p.id_pedido, p.id_cliente, p.delivered_at_missing, p.id_transportadora, pg.paid_at_missing