-- =====================================================================
-- Usuário que o agente de IA vai usar: só leitura.
-- Primeira camada de proteção. Rode como superusuário, depois dos
-- scripts 01 e 02. Troque a senha antes de usar fora do protótipo.
-- Uso: psql -d erp_demo -f 03_usuario_leitura.sql
-- =====================================================================

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ia_leitura') THEN
    CREATE ROLE ia_leitura LOGIN PASSWORD 'troque-esta-senha';
  END IF;
END $$;

GRANT CONNECT ON DATABASE erp_demo TO ia_leitura;
GRANT USAGE ON SCHEMA public TO ia_leitura;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO ia_leitura;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO ia_leitura;

-- Toda sessão deste usuário começa em modo somente leitura.
ALTER ROLE ia_leitura SET default_transaction_read_only = on;
-- Nenhuma consulta pode passar de 15 segundos.
ALTER ROLE ia_leitura SET statement_timeout = '15s';
