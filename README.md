# NovaMart

[![dbt build](https://github.com/LucasPeccinin/novamart/actions/workflows/dbt.yml/badge.svg)](https://github.com/LucasPeccinin/novamart/actions/workflows/dbt.yml)

NovaMart e um projeto de dados para um marketplace brasileiro. Ele combina uma aplicacao web Flask, um banco PostgreSQL, scripts de simulacao e ingestao e um projeto dbt de analytics.

Os dados sao sinteticos. O objetivo e demonstrar, em ambiente local ou em uma EC2, o ciclo completo: cadastro operacional -> ingestao -> staging -> modelos intermediarios -> marts -> analise e alerta.

## Arquitetura

```text
PostgreSQL (schema app)
        |
        | dados operacionais
        v
Scripts Python + Flask
        |
        | dbt source("app")
        v
Schema stg  ->  Schema int  ->  Schema marts
                                   |
                                   v
                     Aplicacao / PDFs / consultas BI
```

### Diagrama do projeto

![Diagrama da arquitetura NovaMart](novamart_diagram.svg)

<!-- Referencia adicional: novamart_diagram.svg -->

## Visao do negocio

O marketplace conecta clientes, sellers e produtos. O ciclo principal e:

1. um cliente compra itens de um ou mais sellers;
2. o pedido passa por pagamento, processamento, envio e entrega;
3. o pagamento pode ser aprovado, cancelado ou reembolsado;
4. a plataforma registra receita, comissoes, margem e avaliacoes;
5. reportes e dashboards ajudam a acompanhar receita, conversao, vendedores e catalogo.

Indicadores principais:

| Objetivo | Dados usados | Entregas |
|---|---|---|
| Receita e pedidos | `app.orders`, status e pagamentos | Receita liquida, ticket medio, comparativo mensal |
| Desempenho por categoria | Itens, produtos e categorias | Ranking de vendas por categoria |
| Desempenho de sellers | Itens e vendedores | Receita e numero de pedidos por seller |
| Margem e comissao | Itens, custo dos produtos e taxa do seller | Comissao aplicada, margem por item e alertas |
| Qualidade comercial | CPF, e-mail, entregas e pagamentos | Flags de excecao em vez de perda silenciosa do registro |
| Satisfacao | Avaliacoes verificadas | Nota media e volume de reviews |

## Aplicacao Flask

O backend esta em `app/` e usa `psycopg2`, Jinja e SQL parametrizado.

- `/`: indicadores gerais e pedidos recentes.
- `/customers`, `/sellers`, `/products`: listagem, busca, cadastro e edicao.
- `/orders`: listagem, criacao simplificada e detalhe de pedido.
- `/reports`: selecao de mes/ano e exportacao de PDF.
- `/api/metrics/<ano>/<mes>`: dados JSON para KPI, serie diaria, categorias, sellers, pagamentos e avaliacoes.
- `/dashboard`: area preparada para embed do Metabase, configurada por `METABASE_SITE_URL` e `METABASE_DASHBOARD_TOKEN`.

`app/database.py` centraliza conexoes e consultas. `app/pdf_generator.py` gera reportes mensais com ReportLab e Matplotlib.

## Scripts e operacao

| Script | Funcao |
|---|---|
| `scripts/create_tables.py` | Cria o schema `app`, extensoes, tabelas e indices. |
| `scripts/create_tables.sql` | DDL SQL equivalente para uso administrativo. |
| `scripts/generate_seed_data.py` | Cria dados sinteticos de clientes, sellers, produtos, pedidos, pagamentos e avaliacoes. |
| `scripts/continuous_ingestion.py` | Cria pedidos e avanca status, estoque e avaliacoes em ciclos. |
| `scripts/inject_bad_data.py` | Injeta cenarios didaticos de dados invalidos para disparar testes dbt. |
| `scripts/run_pipeline.py` | Orquestra ingestao, builds por camada, docs generate e alerta no Discord. |
| `scripts/metabase-token.py` | Gera ou configura o token usado pelo dashboard Metabase. |

### Orquestracao

O pipeline roda as camadas separadamente:

```text
ingestao -> dbt build stg -> dbt build int -> dbt build marts -> dbt docs generate
```

Uma falha interrompe as camadas seguintes. `run_pipeline.py` registra logs em `logs/`, informa falhas do `target/run_results.json` e pode anexar o log a um webhook do Discord.

Comando manual:

```bash
python scripts/continuous_ingestion.py --orders 5
cd novamart_analytics
dbt build
dbt docs generate
dbt docs serve
```

Para reconstruir modelos incrementais:

```bash
cd novamart_analytics
dbt build --full-refresh
```

## Projeto dbt

O projeto esta em `novamart_analytics/` e usa o perfil `novamart_analytics`.

| Camada | Materializacao | Papel |
|---|---|---|
| `models/stg/` | View | Renomeia colunas, padroniza a origem e expõe fontes consistentes. |
| `models/int/` | Incremental | Deduplicacao, enriquecimento, fallback de negocio e flags de qualidade. |
| `models/marts/` | Table | Dimensoes e fatos prontos para consulta e reporting. |
| `tests/` | Singular | Regras de integridade que nao se encaixam em testes genericos. |

Fontes PostgreSQL: `source('app', '<tabela>')`, com banco `novamart` e schema `app`.

### Fluxo analitico

- `stg_orders`, `stg_order_itens`, `stg_payments`, `stg_customers`, `stg_products`, `stg_sellers` e `stg_reviews`: campos padronizados a partir do schema operacional.
- `int_pedidos_enriquecidos`: deduplicacao por pedido e flag `delivered_at_missing`.
- `int_pagamentos_enriquecido`: proxy `pago_em_ajustado` e flag `paid_at_missing`.
- `int_itens_pedido_enriquecido`: receita do item, comissao aplicada e margem por item.
- `dim_customers` e `dim_products`: dimensoes de consulta.
- `fct_pedidos`: margem total, margem sem outliers e flags de pedidos.
- `fct_itens_pedido`: fato detalhado por item, produto, categoria, status e pedido.
- `rpt_pareto_produtos`: receita acumulada e classificacao Pareto A/B.

## Qualidade de dados

### Validacoes automatizadas

- `accepted_values` para dominios conhecidos, como status de pagamento.
- `relationships` para detectar clientes indicados por um ID inexistente.
- `not_null` e `unique` em identificadores conforme a configuracao dos modelos.
- Contrato de dados no modelo de categorias de marketing.
- Teste singular `assert_order_item_price_matches_quantity`, que valida `preco_total = quantidade * preco_unitario`.

### Decisoes de negocio implementadas ou previstas no staging/intermediate

- Pagamento aprovado sem `pago_em`: usar `criado_em` como proxy, sem alterar o cadastro bruto.
- Pagamento pendente: `pago_em` pode permanecer nulo.
- Entrega marcada como entregue sem `entregue_em`: manter o pedido e sinalizar `delivered_at_missing`.
- Taxa de comissao nula: aplicar 15% como fallback.
- Margem negativa: manter o registro e sinalizar `has_negative_margin`; nao fazer imputacao silenciosa.
- Custo nulo: manter o produto no catalogo e excluir apenas os calculos de margem.
- CPF: padronizar numeros em downstream e sinalizar formato invalidamente recuperavel.
- E-mail invalido: manter o cliente e flagar validade; filtrar somente em comunicacao/CRM.

## Dados sinteticos e cenarios didaticos

`generate_seed_data.py` cria volumes padrao de 100 clientes, 15 sellers, 150 produtos e 800 pedidos em uma janela relativa de um ano.

O seed inclui anomalias controladas para treinar limpeza e observabilidade:

- CPF e telefone em formatos diferentes;
- e-mail invalido ou incompleto;
- endereco em strings nao estruturadas;
- custo nulo ou superior ao preco;
- entrega ou pagamento aprovado com data ausente;
- status e referencias fora do dominio esperado;
- item cujo `preco_total` nao corresponde a quantidade e preco unitario.

Use `inject_bad_data.py --case 1|2|3` para repetir estes cenarios. Quando o pipeline encontra uma falha, ele para antes das camadas posteriores e gera log/alerta.

### Definicao de qualidade

Para decisao confiavel, nenhum teste deve validar apenas formato. Em revisoes futuras, preservar estes criterios:

- Unicidade e obrigatoriedade de chaves primarias.
- Integridade referencial entre pedidos, clientes, produtos e sellers.
- Dominios aprovados para status e categorias.
- Reconciliacao monetaria entre quantidade, preco unitario, desconto e total.
- Datas coerentes com o ciclo de status.
- Flags explicitas para dados recuperaveis ou suspeitos.
- Nenhum filtro que apague registros sem documentar o motivo de negocio.

## Executar localmente

Requisitos: Python 3, PostgreSQL e as dependencias em `requirements.txt`.

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

Configure um `DATABASE_URL` no arquivo `.env`:

```dotenv
DATABASE_URL=postgresql://novamart_user:SENHA@localhost:5432/nova_market
DISCORD_WEBHOOK_URL=
METABASE_SITE_URL=
METABASE_DASHBOARD_TOKEN=
```

Inicialize o banco uma unica vez:

```bash
python scripts/create_tables.py
python scripts/generate_seed_data.py
```

Inicie a aplicacao:

```bash
cd app
python app.py
```

A interface ficara em `http://localhost:5000`.

## Deploy resumido

Em uma EC2 Ubuntu:

1. instale Python, PostgreSQL ou use RDS e instale Nginx;
2. configure `DATABASE_URL` em `/home/ubuntu/novamart/.env` com permissao `600`;
3. crie o ambiente virtual e instale `requirements.txt`;
4. execute schema e seed uma unica vez;
5. sirva Flask com Gunicorn em `127.0.0.1:8000`;
6. use Nginx como reverse proxy e configure HTTPS;
7. agende `run_pipeline.py` pelo cron;
8. mantenha logs fora da aplicacao e configure o webhook de alerta.

Para producao, desative o debug do Flask, substitua a chave fixa por uma variavel de ambiente e implemente autenticacao, autorizacao e protecao CSRF.
