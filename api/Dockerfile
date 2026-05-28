# Build context: raiz do projeto (.)
# Necessário para incluir migrations/ e alembic.ini na imagem.
FROM python:3.11-slim

WORKDIR /app

# Dependências de sistema
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq-dev \
    gcc \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Instala dependências Python (camada cacheável)
COPY api/requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

# Copia código da API
COPY api/ ./api/

# Copia migrations e configuração do Alembic (necessários para o CMD)
COPY migrations/ ./migrations/
COPY alembic.ini .

# Roda migrations e sobe a API
# DATABASE_URL vem do environment (docker-compose injeta via env_file + environment)
CMD ["sh", "-c", "alembic upgrade head && uvicorn api.main:app --host 0.0.0.0 --port 8000 --workers 2"]
