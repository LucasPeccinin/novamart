# Módulo 3 — Minhas Anotações de EDA
**Mindus Data School · NovaMart · PostgreSQL**

> **Como usar este arquivo:**
> 1. Rode cada bloco do `Modulo3_EDA_Script.sql` no DBeaver
> 2. Preencha as células `→` com o que você observou
> 3. Marque cada pergunta com: **[PERGUNTAR]** (pro stakeholder) | **[BUG]** (problema técnico) | **[OK]** (esperado)
> 4. No final, leve as questões marcadas como [PERGUNTAR] pra reunião com a Marina
>
> **Não deixe nenhuma célula em branco.** Se não sabe, escreva "não sei — perguntar".

---

## NÍVEL 1 — Volumetria

### 1.1 Contagem de registros
| Tabela | Registros observados | Esperado? |
|---|---|---|
| customers | 100 | Sim |
| sellers | 15 | Sim |
| products | 150 | Sim |
| orders | 800 | Sim |
| order_items | 1823 | Sim |
| payments | 800 | Sim |
| reviews | 488 | Sim |

→ **Observação geral:**
**[OK]**
→ **Alguma tabela surpreendeu? Por quê?**
Baixo número de clientes em comparação à quantidade de pedidos. Média de 8 pedidos por cliente
---

### 1.2 Período dos dados
→ **Primeiro pedido:** 2024-07-01 21:41:44.000
→ **Último pedido:** 2025-12-30 05:19:37.000
→ **Período total coberto:** 546 dias
→ **O volume é consistente ao longo dos meses?** **[OK]** 
Sim, todos os meses possuem dados próximos de quantidade de pedidos
---

### 1.3 Volume mensal
→ **Mês com mais pedidos:** Outubro de 2024
→ **Mês com menos pedidos:** Maio de 2025
→ **Observei alguma sazonalidade?** Não **[OK]** 
---

### 1.4 Status e métodos de pagamento disponíveis
→ **Status existentes no banco (lista completa):**
Pendente, Pagamento Confirmado, Em Processamento, Enviado, Entregue, Cancelado, Reembolsado, Devolvido
→ **Qual ID = "entregue"?** 5
→ **Qual ID = "cancelado"?** 6
→ **Métodos de pagamento ativos:** **[OK]** 
Todos: Cartão de Crédito, Cartão de Débito, PIX, Boleto Bancário, Carteira Digital
---

## NÍVEL 2 — Auditoria de NULLs

### 2.1 NULLs em customers

| Campo | Total NULL | % | Esperado ou Bug? |
|---|---|---|---|
| cpf | 5 | 5 | Bug |
| email | 1 | 1 | Bug |
| telefone | 0 | 0 | Esperado |
| data_nascimento | 0 | 0 | Esperado |
| cep | 0 | 0 | Esperado |

→ **Campos que me preocuparam:**
cpf e email
→ **Pergunta(s) pro stakeholder:**
**[PERGUNTAR]** Quais campos são obrigatórios no preenchimento do cadastro de clientes?
---

### 2.2 NULLs em products

→ **% de produtos com preco_custo NULL:** 10%
→ **O que acho que significa um preco_custo NULL:** [BUG]
→ **Pergunta:** Como devemos tratar produtos com preço de custo inexistente?

---

### 2.3 NULLs em orders (datas)

→ **Pedidos sem delivered_at:** 292
→ **Pedidos sem tracking_code:** 97
→ **Faz sentido um pedido ter status "entregue" sem entregue_em?** [PERGUNTAR]
→ **Pergunta:**
Como a data de entrega é preenchida no sistema? Qual é o fluxo entre a operação e o sistema?
---

### 2.4 NULLs em payments (por status)

| Status | Total | Sem paid_at | % sem data |
|---|---|---|---|
| approved | 669 | 25 | 3,73 |
| pending | 23 | 23 | 0 |
| outros | 88 | 88 | 0 |

→ **Pagamento 'approved' sem paid_at é:** [BUG]
→ **Pergunta:** Como é feita a integração entre o pagamento e o preenchimento do sistema?

---

### 2.5 NULLs em sellers

→ **Sellers sem taxa_comissao:** 0
→ **O que usar quando taxa é NULL?** [PERGUNTAR]
→ **Pergunta:** Todos os vendedores são elegíveis para receber comissão?

---

## NÍVEL 3 — Distribuições

### 3.1 Pedidos por status

→ **Distribuição que observei (top 3 status):** entregue, enviado, cancelado

→ **Parece saudável? Algum status com % inesperado?** **[OK]** Sim 

---

### 3.2 Receita por estado (top 5)

| Estado | Receita | Ticket Médio |
|---|---|---|
| 1. | SP | 376522.13 | 2295.87
| 2. | RJ | 251755.20 | 2288.68
| 3. | PR | 216284.99 | 3327.46
| 4. | MG | 210464.74 | 2964.29
| 5. | PE | 192139.08 | 3049.83

→ **O estado líder faz sentido para o perfil do marketplace?** **[OK]**  Sim

---

### 3.3 Distribuição de preços
→ **Faixa com mais produtos:** de 100 a 300
→ **Produto mais caro encontrado (aprox):** Placa de Vídeo Razer
→ **Há outliers de preço que parecem erro de cadastro?** **[OK]**  Não

---

### 3.4 Top 3 produtos mais vendidos

| Produto | SKU | Unidades vendidas |
|---|---|---|
| 1. Barraca Camping 8 Pessoas | ESP-CAM-00001 | 32 |
| 2. Notebook Consul i5 8GB | INF-NOT-00001 | 30 |
| 3. Quadro Decorativo Clássico | DEC-QUA-00007 | 30 |

→ **Esses produtos têm boa margem ou são volume sem lucro?**
o produto top 1 não possui preço de custo cadastrado, não é possível metrificar. O produto 2 possui boa margem e o produto 3 possui margem menor
---

### 3.5 Sellers por volume
→ **Há sellers com avaliação alta (≥ 4.5) e volume baixo de pedidos?** sim 
→ **Lista de sellers nessa situação (se houver):**
Vieira da Mata S.A.
Vieira Freitas S.A.
da Mata - ME

→ **Possível causa:** [PERGUNTAR] / [Seller novo] / [Produto de nicho]
não sei - perguntar
---

### 3.6 Distribuição de avaliações
→ **Nota mais frequente:** 5
→ **% de notas 5:** 45,5
→ **% de notas 1:** 3,3
→ **Distribuição parece real ou fabricada?** **[OK]** Parece real 

---

## NÍVEL 4 — Consistência de FKs

| Verificação | Resultado | Problema? |
|---|---|---|
| Pedidolis sem cliente | 0 | Não |
| Itens sem produto | 0 | Não |
| Pedidos sem pagamento | 0 | Não |
| Pedidos com 2+ pagamentos | 0 | Não |
| Reviews sem pedido | 0 | Não |
| Produtos sem categoria | 0 | Não |

→ **Alguma inconsistência de FK encontrada?** Não
→ **O que fazer com registros órfãos?** Não foram encontrados registros órfãos
**[OK]** 
---

## NÍVEL 5 — Anomalias Investigadas

### 5.1 Pedidos "entregues" sem data de entrega
→ **Quantidade:** 23
→ **% do total de pedidos entregues:** 5,2
→ **Classifico como:** [Regra de negócio — PERGUNTAR]
→ **Pergunta exata pro stakeholder:** Como é feita a integração entre a entrega e o preenchimento sistêmico da informação?

---

### 5.2 Pagamentos aprovados sem data
→ **Quantidade:** 25
→ **% dos pagamentos aprovados:** 3,7
→ **Classifico como:** [BUG de pipeline]
→ **Pergunta exata pro stakeholder:** Como é feita a integração entre o pagamento e o preenchimento sistêmico?

---

### 5.3 Produtos com margem negativa
→ **Quantidade:** 8
→ **Categoria mais afetada:** Beleza
→ **São promoções intencionais ou erro de cadastro?** [PERGUNTAR]
→ **Pergunta exata pro stakeholder:** Qual a recorrência de criação de promoções? Faz sentido existir margens de lucro negativas mesmo em condições promocionais?

---

### 5.4 CPF em múltiplos formatos

| Formato | Quantidade | % |
|---|---|---|
| Com máscara (XXX.XXX.XXX-XX) | 65 | |
| Só números (11 dígitos) | 21 | |
| Formato inválido | 9 | |
| NULL | 5 | |

→ **De onde vieram os formatos diferentes?** [PERGUNTAR]
→ **Devemos normalizar no dbt?** sim
→ **Pergunta exata pro stakeholder:** qual é o formato canônico do CPF?

---

### 5.5 Emails inválidos
→ **Sem arroba:** 2
→ **Sem domínio:** 4
→ **Total inválidos:** 1
→ **O que fazer com esses emails no modelo?** [PERGUNTAR] 
→ **Pergunta exata pro stakeholder:** email inválido — bloquear cadastro ou marcar como inválido?

---

## CONSOLIDADO — Perguntas para o Stakeholder

> Copie aqui todas as perguntas marcadas como [PERGUNTAR] nos níveis anteriores.
> Esta lista é o que você vai levar pra reunião com a Marina.

1. Quais campos são obrigatórios no preenchimento do cadastro de clientes?
2. Como a data de entrega é preenchida no sistema? Qual é o fluxo entre a operação e o sistema?
3. Como é feita a integração entre o pagamento e o preenchimento do sistema?
4. Todos os vendedores são elegíveis para receber comissão?
5. Qual a recorrência de criação de promoções? Faz sentido existir margens de lucro negativas mesmo em condições promocionais?
6. qual é o formato canônico do CPF?
7. email inválido — bloquear cadastro ou marcar como inválido?
8. Como devemos tratar produtos com preço de custo inexistente?

---

## CONSOLIDADO — Bugs para Reportar à Engenharia

> Itens marcados como [BUG] que não precisam de decisão de negócio — apenas correção técnica.

1. Pagamento 'approved' sem paid_at
2. preco_custo NULL

---

## CONSOLIDADO — Decisões já claras (não precisa perguntar)

> Coisas que você entendeu pelo contexto e não precisam de validação com stakeholder.

1.
2.
3.

---

*Próximo passo: leve as perguntas do consolidado pra sessão com a Marina (STAKEHOLDER_SKILL.md).*