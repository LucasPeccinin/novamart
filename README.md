# NovaMart

NovaMart é uma aplicação web demonstrativa de marketplace brasileiro. O projeto combina uma interface administrativa em Flask, dados relacionais em PostgreSQL, indicadores operacionais, geração de relatórios PDF e scripts para popular e simular a atividade do marketplace.

> O projeto usa dados sintéticos e não implementa um fluxo real de compra, integração com gateway de pagamento, autenticação ou autorização de usuários.

## Panorama da aplicação

### Funcionalidades

- **Visão geral (`/`)**: receita não cancelada/reembolsada, quantidade de pedidos, clientes, sellers e produtos ativos, avaliação média e pedidos recentes.
- **Clientes (`/customers`)**: listagem, busca e cadastro/edição de clientes.
- **Sellers (`/sellers`)**: listagem, busca e cadastro/edição de vendedores do marketplace.
- **Produtos (`/products`)**: listagem, busca e cadastro/edição, associados a seller, categoria e subcategoria.
- **Pedidos (`/orders`)**: listagem e busca, criação simplificada, detalhes com itens e pagamento associado. A criação grava pedido, itens e um pagamento pendente.
- **Relatórios (`/reports`)**: seleção de mês/ano e download de relatório PDF com indicadores, gráficos e rankings.
- **Métricas (`/api/metrics/<ano>/<mês>`)**: endpoint JSON com receita, pedidos, ticket médio, comparativo mensal, categorias e sellers de destaque, pagamentos, receita diária, status, novos clientes e avaliações.
- **Dashboard (`/dashboard`)**: placeholder para incorporar um dashboard Metabase por iframe; não há URL ou token de embed configurado no repositório.

A interface usa Flask e templates Jinja em `app/templates/`. A lógica de consultas fica em `app/database.py`; os relatórios são montados em `app/pdf_generator.py` com ReportLab e Matplotlib.

## Dados de backend

O backend usa PostgreSQL. As tabelas da aplicação ficam no schema `app` e são acessadas explicitamente com nomes como `app.orders`. A estrutura é criada por `scripts/create_tables.py`, que também habilita a extensão `pgcrypto`; `scripts/create_tables.sql` contém DDL equivalente, mas o caminho documentado neste README usa o script Python.

### Entidades principais

| Grupo | Tabelas | Conteúdo |
| --- | --- | --- |
| Cadastros | `customers`, `sellers`, `products` | Clientes, vendedores, catálogo, estoque, categorias e dados de contato. |
| Pedidos | `orders`, `order_items`, `order_statuses` | Pedido, cliente, status e itens com preço registrado na compra e seller associado. |
| Pagamentos e entrega | `payments`, `payment_methods`, `shipping_companies` | Valor, método, status do pagamento, parcelas, transportadora e rastreamento. |
| Marketplace | `coupons`, `seller_payouts`, `platform_config` | Cupons, repasses aos sellers e parâmetros comerciais. |
| Avaliações e dimensões | `reviews`, `seller_categories`, `product_categories`, `product_subcategories` | Avaliações de produtos/sellers e tabelas de classificação. |

As chaves estrangeiras ligam produtos a sellers e categorias, pedidos a clientes e status, itens a pedidos/produtos/sellers, e pagamentos a pedidos/métodos. Valores monetários usam `NUMERIC`; datas de cadastro e movimentação usam `TIMESTAMP`. Os nomes de colunas do banco são majoritariamente em português, por exemplo `id_cliente`, `data_pedido`, `valor_total` e `preco_unitario`.

### Dados de exemplo e regras

`scripts/generate_seed_data.py` popula dimensões, clientes, sellers, produtos, cupons, pedidos/itens/pagamentos, avaliações e repasses. Os valores padrão definidos no próprio script são 100 clientes, 15 sellers, 150 produtos, 800 pedidos e 10 cupons. Os pedidos sintéticos cobrem julho de 2024 a dezembro de 2025. O seed insere dados; execute-o apenas uma vez em uma base nova, pois não é um processo de limpeza ou atualização idempotente.

Os dados simulam um marketplace, incluindo estados de pedido (pendente, pagamento confirmado, processamento, enviado, entregue, cancelado, reembolsado e devolvido), diferentes métodos de pagamento, frete, comissões e repasses. Há anomalias intencionais para exercícios de qualidade de dados, como CPF/telefone em formatos variados, emails inválidos, custo de produto superior ao preço, produtos de terceiros sem nome, e pedidos/pagamentos com datas ou rastreamento ausentes. A descrição de regras detalhada está em `scripts/BUSINESS_RULES.md`; alguns volumes ali são estimativas e diferem dos padrões atuais do gerador.

`scripts/continuous_ingestion.py` foi criado para simular novos pedidos, avançar status, atualizar estoque e gerar clientes/avaliações. **No estado atual, o script não inicia:** o construtor `argparse.ArgumentParser` recebe `descricao=` em vez do parâmetro `description=`. Corrija esse argumento antes de usar o script com `--orders` ou `--loop`.

### Configuração do banco

A conexão aceita `DATABASE_URL` ou, alternativamente, as variáveis abaixo. Em desenvolvimento, os módulos tentam carregar `.env` da raiz do repositório; o arquivo já está ignorado pelo Git.

```dotenv
DATABASE_URL=postgresql://novamart_user:SENHA@localhost:5432/nova_market
# Alternativa a DATABASE_URL:
# DB_HOST=localhost
# DB_PORT=5432
# DB_NAME=nova_market
# DB_USER=novamart_user
# DB_PASS=SENHA
```

## Rodar localmente

Requisitos: Python 3 e PostgreSQL acessível. Na raiz do repositório:

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

Crie um banco e um usuário PostgreSQL, configure `DATABASE_URL` no `.env` e inicialize o esquema e os dados:

```bash
python scripts/create_tables.py
python scripts/generate_seed_data.py
```

Inicie o servidor de desenvolvimento:

```bash
cd app
python app.py
```

Acesse `http://localhost:5000`. O servidor embutido do Flask está configurado com `debug=True` e serve somente para desenvolvimento.

## Publicar em uma EC2

Os passos abaixo assumem uma instância Ubuntu, acesso SSH e um PostgreSQL local ou RDS. Em produção, prefira PostgreSQL gerenciado (RDS) ou mantenha o banco em uma rede privada.

### 1. Preparar a instância e o banco

No Security Group da EC2, permita SSH apenas do seu IP e HTTP/HTTPS conforme necessário. Não abra a porta PostgreSQL ao público: em caso de RDS, permita a porta 5432 somente a partir do Security Group da EC2. Para uma instância dedicada ao banco, instale e configure PostgreSQL separadamente.

Instale dependências do sistema e obtenha o projeto:

```bash
sudo apt update
sudo apt install -y python3 python3-venv python3-pip nginx
git clone <URL_DO_REPOSITORIO> novamart
cd novamart
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
pip install gunicorn
```

Crie no PostgreSQL o banco `nova_market` e um usuário com permissão de proprietário/criação das tabelas. Configure `/home/ubuntu/novamart/.env` com `DATABASE_URL` (ou as variáveis `DB_*`), apontando para o endpoint e as credenciais corretos. Restrinja a leitura do arquivo:

```bash
chmod 600 /home/ubuntu/novamart/.env
```

Execute o schema e o seed uma única vez, a partir da raiz do projeto:

```bash
cd /home/ubuntu/novamart
source venv/bin/activate
python scripts/create_tables.py
python scripts/generate_seed_data.py
```

### 2. Executar com Gunicorn e systemd

O Gunicorn deve importar o objeto Flask `app` a partir do diretório `app/`. Crie `/etc/systemd/system/novamart.service`:

```ini
[Unit]
Description=NovaMart Flask application
After=network.target

[Service]
User=ubuntu
Group=www-data
WorkingDirectory=/home/ubuntu/novamart/app
EnvironmentFile=/home/ubuntu/novamart/.env
ExecStart=/home/ubuntu/novamart/venv/bin/gunicorn --workers 3 --bind 127.0.0.1:8000 app:app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
```

Ative e verifique o serviço:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now novamart
sudo systemctl status novamart
sudo journalctl -u novamart -f
```

### 3. Publicar via Nginx

Configure um virtual host Nginx para encaminhar requisições ao Gunicorn local, substituindo `SEU_DOMINIO` pelo domínio da aplicação:

```nginx
server {
    listen 80;
    server_name SEU_DOMINIO;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Habilite a configuração em `/etc/nginx/sites-available/novamart`, crie um link em `sites-enabled`, valide e recarregue:

```bash
sudo ln -s /etc/nginx/sites-available/novamart /etc/nginx/sites-enabled/novamart
sudo nginx -t
sudo systemctl reload nginx
```

Configure DNS e HTTPS (por exemplo, com Certbot) antes de expor a aplicação na internet.

### Cuidados antes de produção

- `app/app.py` define uma chave Flask fixa (`novamart-dev-secret-key`); substitua-a por um segredo forte e protegido antes do deploy. O código atual não lê essa chave do ambiente.
- A aplicação não tem login, autorização, proteção CSRF ou controles de acesso aos cadastros e relatórios. Não a disponibilize publicamente sem implementar esses controles ou restringir o acesso por rede.
- Nunca execute `python app.py` em produção; use Gunicorn atrás do Nginx, mantenha o debug desligado e não exponha a porta 8000 publicamente.
- Mantenha `.env` fora do controle de versão e limite suas permissões. Use credenciais distintas e backups para o banco de produção.
- O dashboard Metabase precisa de configuração de embed separada. A ingestão contínua requer a correção do parâmetro `descricao` descrita acima antes de ser agendada.