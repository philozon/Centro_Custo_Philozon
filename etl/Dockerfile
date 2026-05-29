FROM python:3.11-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    unixodbc \
    unixodbc-dev \
    gcc \
    && rm -rf /var/lib/apt/lists/*

COPY etl/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY etl/ ./etl/

CMD ["python", "-m", "etl.pipeline"]