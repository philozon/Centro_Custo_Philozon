# Build context: raiz do projeto (.)
# O ETL usa imports `from etl.config import ...` — precisa do pacote etl/ no path.
FROM python:3.11-slim

WORKDIR /app

# Dependências de sistema (ODBC para Firebird)
RUN apt-get update && apt-get install -y --no-install-recommends \
    unixodbc \
    unixodbc-dev \
    gcc \
    curl \
    && rm -rf /var/lib/apt/lists/*

# TODO: Se o seu servidor tiver o driver Firebird ODBC instalado via pacote,
# adicione aqui. Exemplo para IBPhoenix:
#   RUN apt-get install -y firebird3.0-utils libib-util
# Ou copie o driver já instalado para /opt/firebird e configure /etc/odbcinst.ini

# Instala dependências Python
COPY etl/requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

# Copia o pacote ETL
COPY etl/ ./etl/

# Executa como módulo Python para manter os imports `from etl.X import` funcionando
# Sobrescreva o command no docker-compose para passar --ano/--mes/--codemp
CMD ["python", "-m", "etl.pipeline"]
