Seção 2.1 — Decisões da Reunião com a Marina
| Tema | Pergunta levada | Decisão final da Marina | Impacto no modelo |
|---|---|---|---|
| preco_custo NULL | Tratar como zero ou excluir? | Excluir da análise de margem | Filtrar WHERE preco_custo IS NOT NULL |
| pago_em NULL (approved) | Bug ou regra? | Bug de pipeline
— usar criado_em como proxy | Documentar no dbt como decisã

Tema | Pergunta levada | Decisão final da Marina | Impacto no modelo |
|---|---|---|---|
Data de entrega | Como a data de entrega é preenchida no sistema? Qual é o fluxo entre a operação e o sistema? | Pedidos só devem ser considerados Entregues após confirmação da transportadora; se entregue_em estiver nulo nessa situação, não descartar o pedido. | Criar flag delivered_at_missing = true quando o status for entregue e a data estiver nula, mantendo os registros no pipeline. |
Pagamento e Faturamento | Como é feita a integração entre o pagamento e o preenchimento do sistema? | Em pagamentos aprovados sem data, adotar criado_em como proxy; para pagamentos pendentes, manter pago_em nulo normalmente. | Tratar nulos em pago_em com regra condicional: coalesce(pago_em, criado_em) se status for aprovado, mantendo null se pendente. |
Comissão de Vendedores | Todos os vendedores são elegíveis para receber comissão? | Quando taxa_comissao for nula, adotar o valor padrão de 15%. | Aplicar coalesce(taxa_comissao, 0.15) no cálculo de comissões/repasse a vendedores. |
Margem e Promoções | Qual a recorrência de criação de promoções? Faz sentido existir margens de lucro negativas mesmo em condições promocionais? | Tratar margem negativa como dado suspeito; promoções existem, mas são pouco frequentes e não substituem essa validação. | Criar flag de auditoria/qualidade has_negative_margin = true para isolar ou sinalizar registros anômalos. |
Cadastro de Clientes / Documento (CPF) | Qual é o formato canônico do CPF? | Normalizar o CPF para 11 dígitos numéricos no staging e sinalizar quando o formato for completamente inválido. | Aplicar limpeza/regex para manter apenas 11 dígitos e criar a flag booleana cpf_invalido = true para formatos irrecuperáveis. |
Qualidade de Dados / Contato (E-mail) | E-mail inválido — bloquear cadastro ou marcar como inválido? | Manter o cliente na base cadastral geral e marcar email_valido = false, filtrando somente em análises de comunicação. | Criar flag email_valido = false sem descartar a linha na dimensão de clientes; aplicar filtro apenas nos datamarts/análises de CRM/comunicação. |
Catálogo e Custos | Como devemos tratar produtos com preço de custo inexistente? | Não substituir o custo por zero nem remover o produto do catálogo, apenas excluí-lo das análises de margem. | Manter preco_custo como null (sem imputação de 0) e filtrar produtos com custo nulo exclusivamente nos cálculos e métricas de margem. |
Regras Cadastrais (Obrigatoriedade) | Quais campos são obrigatórios no preenchimento do cadastro de clientes? | As regras confirmadas focaram no tratamento downstream de CPF e e-mail inválidos (permitindo a retenção no cadastro com flags específicas). | Não descartar registros incompletos no ingestion/staging; preferir sinalização por flags de validação em vez de filtros rígidos de obrigatoriedade. |

Seção 2.2 — Sumário da Conversa com a Marina
Regras de negócio confirmadas:
- Data de entrega: pedidos só devem ser considerados Entregues após confirmação da transportadora. Se entregue_em estiver nulo nessa situação, registre delivered_at_missing = true, sem descartar o pedido.
- Pagamento aprovado sem data: use criado_em como proxy de pago_em.
- Pagamento pendente: pago_em nulo é normal.
- Margem negativa: trate como dado suspeito com has_negative_margin = true; promoções existem, mas são pouco frequentes e não substituem essa validação.
- CPF: normalize para 11 dígitos numéricos no staging. Registre cpf_invalido = true quando o formato for completamente inválido.
- Email: mantenha o cliente no cadastro geral e marque email_valido = false; filtre somente nas análises de comunicação.
- Preço de custo nulo: exclua o produto da análise de margem, mas não do catálogo. Não substitua o custo por zero.
- Comissão padrão: quando taxa_comissao estiver nula, considere 15%.

Perguntas sem decisão:
- Campos obrigatórios do cadastro de clientes.
- Elegibilidade de todos os vendedores para comissão.
- Essas regras dependem de confirmação operacional e não foram definidas nesta conversa.

Direcionamento por caso:
- Excluir: somente produtos sem custo da análise de margem, não do catálogo.
- Manter com flag: entregas sem data, margens negativas, CPFs inválidos, emails inválidos.
- Usar fallback: data de pagamento aprovada e taxa de comissão padrão.
- Enviar ao Bruno: detalhes técnicos de integrações, infraestrutura e pipeline.
- Validar operacionalmente: campos obrigatórios do cliente e elegibilidade de comissão.

Seção 2.3 — Bugs para Reportar à Engenharia
- [BUG] Falha conhecida na atualização automática de entregue_em em algumas integrações com transportadoras.
- [BUG] Valores vazios em pago_em podem decorrer de uma migração de gateway ocorrida em 2024.
- [BUG] Margens negativas podem indicar erro de cadastro, promoção ou custo desatualizado.
- [BUG] CPF e email inválidos são herdados de sistemas antigos ou de validações deficientes.

Seção 2.4 — Decisões Já Claras (sem precisar perguntar)