# Deploy — FP&A Financeiro

## Pré-requisitos no servidor

- Docker Engine 24+ e Docker Compose v2
- Porta 80 liberada no firewall
- Acesso de rede ao SIA (Firebird) na porta 3050

---

## 1. Configure o `.env`

```bash
cp .env.example .env   # se ainda não fez
nano .env
```

Campos obrigatórios a preencher:

| Variável | O que colocar |
|---|---|
| `DW_PASSWORD` | Senha forte para o PostgreSQL (ex: `openssl rand -hex 16`) |
| `APP_SECRET_KEY` | Chave aleatória ≥32 chars (ex: `python3 -c "import secrets; print(secrets.token_hex(32))"`) |
| `MB_DB_PASS` | Senha para o usuário metabase_user no Postgres |
| `MB_SITE_URL` | URL pública do Metabase (ex: `http://192.168.1.100/metabase`) |
| `SIA_PASSWORD` | Senha do usuário SIA |
| `VITE_EMPRESA_CODEMP` | EMP_COD da empresa principal no SIA |

> **Atenção:** `DATABASE_URL` no `.env` usa `@localhost:5432` por padrão. Para Docker, o host deve ser `db`. O `docker-compose.yml` já injeta a URL correta sobrescrevendo essa variável via `environment:`, então não precisa mudar.

---

## 2. Ajuste as senhas do banco no init.sql

O arquivo `infra/postgres/init.sql` cria o usuário `metabase_user` com a senha padrão `metabase_user_changeme`. **Esse script roda apenas uma vez** (primeira criação do volume). Troque pela mesma senha do `MB_DB_PASS` no `.env` antes de subir pela primeira vez:

```bash
# Edite a linha CREATE ROLE metabase_user ... PASSWORD '...'
nano infra/postgres/init.sql
```

---

## 3. Suba tudo

```bash
docker compose up -d --build
```

O processo vai:
1. Subir o PostgreSQL e aguardar o healthcheck
2. Compilar o frontend React (pode demorar 2-3 min na primeira vez)
3. Rodar `alembic upgrade head` (cria todas as tabelas)
4. Subir a API, Metabase e Nginx

Acompanhe os logs:

```bash
docker compose logs -f api      # ver migrations + startup
docker compose logs -f nginx    # ver build do frontend
```

---

## 4. Verifique se subiu

```bash
# Todos os serviços healthy?
docker compose ps

# API respondendo?
curl http://localhost/health

# Docs interativa
xdg-open http://localhost/docs         # Linux
start http://localhost/docs            # Windows
```

---

## 5. Rodar o ETL

O ETL não roda automaticamente. Execute manualmente quando quiser importar dados do SIA:

```bash
# Mês/ano atual
docker compose run --rm etl

# Mês específico
docker compose run --rm etl python -m etl.pipeline --ano 2025 --mes 6

# Empresa específica
docker compose run --rm etl python -m etl.pipeline --ano 2025 --mes 6 --codemp 2
```

> **Nota sobre o driver ODBC Firebird:** o `etl/Dockerfile` instala o `unixodbc` mas não o driver do Firebird (varia conforme a versão do servidor SIA). Consulte `docs/ETL.md` para instruções de instalação do driver correto.

---

## 6. Acesso aos serviços

| Serviço | URL |
|---|---|
| Frontend | `http://SEU-IP/` |
| API (docs) | `http://SEU-IP/docs` |
| Metabase | `http://SEU-IP/metabase` |

---

## Comandos úteis

```bash
# Parar tudo (mantém dados)
docker compose down

# Parar e apagar volumes (ATENÇÃO: apaga o banco)
docker compose down -v

# Rebuild apenas um serviço
docker compose up -d --build api

# Ver logs em tempo real
docker compose logs -f

# Rodar migrations manualmente
docker compose exec api alembic upgrade head

# Acessar o banco
docker compose exec db psql -U fpa_user -d financeiro_dw
```

---

## Troubleshooting

**API não sobe — erro de migrations:**
```bash
docker compose logs api
# Se aparecer "alembic.util.exc.CommandError: Can't locate revision"
docker compose exec api alembic stamp head  # força o estado
docker compose restart api
```

**Frontend mostra tela branca:**
```bash
docker compose logs nginx
# Se o build falhou, recrie:
docker compose build --no-cache nginx
docker compose up -d nginx
```

**ETL — "Cannot find working tool" (Firebird ODBC):**
O driver ODBC não está instalado na imagem. Edite `etl/Dockerfile` e adicione a instalação do driver antes de rodar o pipeline. Consulte `docs/ETL.md`.

**Metabase demorando para abrir:**
Normal no primeiro boot (JVM aquecendo). Aguarde até 3 minutos. Verifique com:
```bash
docker compose logs metabase | tail -20
```
