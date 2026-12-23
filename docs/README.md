# NovaMart — Pipeline Analítico End-to-End

Marketplace fictício com dados sintéticos realistas, usado para construir um pipeline completo: aplicação → PostgreSQL → dbt → metabase, orquestrado por cron, com alertas automáticos de falha.

![Arquitetura](novamart_diagram.svg)

**Stack:** Python · Flask · PostgreSQL (RDS) · dbt · Metabase · AWS EC2 · Docker

# O pipeline detecta as próprias falhas
Um script injeta dados inválidos de propósito. O teste do dbt falha, o
orquestrador para as camadas seguintes e o alerta chega no Discord com o log.
![Alertas de falha e de sucesso no Discord](alerts.png)

# Modelagem
![Lineage do dbt](lineage.png)

# Dashboard
![Dashboard no Metabase](metabase.png)