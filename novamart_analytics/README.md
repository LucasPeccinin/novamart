# novamart_analytics
Projeto dbt do NovaMart. Transforma os dados transacionais do schema `app`
em modelos analíticos em três camadas.
-# Camadas
| Camada | Materialização | O que faz |
| -------------- | -------------- | ------------------------------------------- |
| `staging` | view | padroniza nomes e tipos, 1:1 com a origem |
| `intermediate` | incremental | aplica regras de negócio, janela por data |
| `marts` | table | dimensões, fatos e relatórios prontos pro BI |
-# Como rodar
```bash
dbt build
dbt docs generate -& dbt docs serve
```
-# Convenção de nomes
Prefixos em inglês (`stg_`, `int_`, `dim_`, `fct_`, `rpt_`) e colunas em
português, para acompanhar a linguagem do negócio.