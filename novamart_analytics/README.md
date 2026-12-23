# NovaMart Analytics

Projeto dbt para transformar os dados operacionais do schema PostgreSQL `app` em modelos analiticos consistentes.

## Estrutura

```text
models/
  stg/   padronizacao das fontes
  int/   enriquecimento e regras de negocio
  marts/ fatos e dimensoes consumiveis
tests/   validacoes singulares
```

Configuracao em `dbt_project.yml`:

- staging: views no schema `stg`;
- intermediate: incremental no schema `int`;
- marts: tabelas no schema `marts`.

## Fontes e referencias

As fontes ficam em `models/sources.yml` e apontam para o banco `novamart`, schema `app`:

- `orders`
- `customers`
- `products`
- `order_items`
- `payments`
- `reviews`
- `sellers`
- `order_statuses`
- `product_categories`

## Fluxo

1. **Staging**: renomeia IDs e campos em portugues, faz conversoes basicas e exposicao uniforme.
2. **Intermediate**: deduplica pedidos, usa incrementais com chave e filtro de atualizacao, calcula receita/comissao/margem e cria flags.
3. **Marts**: entrega dimensoes e fatos para analises de vendas, margem, pagamentos e Pareto.

## Regras de qualidade

- Validar valores permitidos em status.
- Validar relacionamentos e chaves obrigatorias.
- Validar unicidade de pedidos e itens.
- Validar reconciliacao de valor dos itens.
- Preservar registros com excecoes e criar flags, em vez de remover dados silenciosamente.
- Usar fallback de negocio apenas quando aprovado: comissao 15%, data de pagamento aprovada igual a `criado_em`.

## Comandos

```bash
cd novamart_analytics
dbt deps
dbt build
dbt test
dbt docs generate
dbt docs serve
```

Para validar uma camada isolada:

```bash
dbt build --select path:models/stg
dbt build --select path:models/int
dbt build --select path:models/marts
```
