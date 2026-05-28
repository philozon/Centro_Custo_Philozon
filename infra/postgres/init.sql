-- Executado APENAS na primeira criação do container PostgreSQL.
-- Para alterar senhas depois: entre no psql e use ALTER ROLE.

-- Schemas do DW
CREATE SCHEMA IF NOT EXISTS dw;
CREATE SCHEMA IF NOT EXISTS app;

-- ── Usuário de leitura para o Metabase (somente SELECT no DW) ────────────
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'metabase_reader') THEN
        -- Senha padrão inicial — altere com: ALTER ROLE metabase_reader PASSWORD 'nova_senha';
        CREATE ROLE metabase_reader WITH LOGIN PASSWORD 'metabase_reader_changeme';
    END IF;
END
$$;

-- ── Usuário de metadados internos do Metabase ─────────────────────────────
-- ATENÇÃO: esta senha deve ser igual a MB_DB_PASS no seu .env
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'metabase_user') THEN
        CREATE ROLE metabase_user WITH LOGIN PASSWORD '2VJVTdY4us2Tkds5fN' CREATEDB;
    END IF;
END
$$;

-- Banco separado para metadados internos do Metabase
SELECT 'CREATE DATABASE metabase OWNER metabase_user'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'metabase') \gexec

-- ── Permissões de leitura no DW para o metabase_reader ───────────────────
GRANT USAGE ON SCHEMA dw TO metabase_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA dw TO metabase_reader;
-- Aplica para tabelas e views criadas no futuro pelo fpa_user
ALTER DEFAULT PRIVILEGES FOR ROLE fpa_user IN SCHEMA dw
    GRANT SELECT ON TABLES TO metabase_reader;
