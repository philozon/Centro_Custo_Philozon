# ── Stage 1: Build do frontend React ────────────────────────────────────────
# VITE_API_URL=/api/v1 → chamadas passam pelo proxy do nginx (sem hardcode de IP)
FROM node:20-alpine AS frontend

WORKDIR /app

# Instala dependências (aproveita cache do Docker se package.json não mudou)
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci --prefer-offline

# Copia o código fonte
COPY frontend/ ./

# Build com as variáveis de produção
# ARGs podem ser sobrescritos no docker-compose (build.args)
ARG VITE_API_URL=/api/v1
ARG VITE_EMPRESA_CODEMP=1
ENV VITE_API_URL=http://192.168.70.90/api/v1
ENV VITE_EMPRESA_CODEMP=$VITE_EMPRESA_CODEMP

RUN npm run build

# ── Stage 2: Nginx servindo o frontend e fazendo proxy da API ───────────────
FROM nginx:1.25-alpine

# Remove config padrão do nginx
RUN rm /etc/nginx/conf.d/default.conf

# Copia nossa configuração customizada
COPY infra/nginx/nginx.conf /etc/nginx/nginx.conf

# Copia o build do React para o diretório do nginx
COPY --from=frontend /app/dist /usr/share/nginx/html

EXPOSE 80
