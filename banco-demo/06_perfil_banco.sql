-- =====================================================================
-- Perfil do banco: lê a estrutura e uma amostra dos dados de cada campo.
-- É a matéria-prima do dicionário de dados. Serve para qualquer banco
-- PostgreSQL de cliente: só troque o schema na última linha do WHERE.
-- Não cria nada e não altera nada: roda até com o usuário ia_leitura.
-- Uso: psql -U ia_leitura -d erp_demo -f 06_perfil_banco.sql
-- =====================================================================
SELECT
  c.table_name  AS tabela,
  c.column_name AS campo,
  c.data_type || COALESCE('(' || c.character_maximum_length || ')', '') AS tipo,
  (xpath('/row/n/text()', query_to_xml(format(
     'SELECT COUNT(*) AS n FROM %I.%I', c.table_schema, c.table_name), false, true, '')))[1]::text::bigint AS linhas,
  (xpath('/row/n/text()', query_to_xml(format(
     'SELECT COUNT(*) AS n FROM %I.%I WHERE %I IS NULL', c.table_schema, c.table_name, c.column_name), false, true, '')))[1]::text::bigint AS nulos,
  (xpath('/row/n/text()', query_to_xml(format(
     'SELECT COUNT(DISTINCT %I) AS n FROM %I.%I', c.column_name, c.table_schema, c.table_name), false, true, '')))[1]::text::bigint AS distintos,
  (xpath('/row/v/text()', query_to_xml(format(
     'SELECT string_agg(v, '' | '') AS v FROM (SELECT DISTINCT %I::text AS v FROM %I.%I WHERE %I IS NOT NULL ORDER BY 1 LIMIT 6) s',
     c.column_name, c.table_schema, c.table_name, c.column_name), false, true, '')))[1]::text AS amostra,
  CASE
    WHEN c.data_type IN ('character', 'character varying')
     AND (xpath('/row/n/text()', query_to_xml(format(
          'SELECT COUNT(*) AS n FROM %I.%I WHERE %I IS NOT NULL AND %I !~ ''^(19|20)[0-9]{6}$''',
          c.table_schema, c.table_name, c.column_name, c.column_name), false, true, '')))[1]::text::bigint = 0
     AND (xpath('/row/n/text()', query_to_xml(format(
          'SELECT COUNT(*) AS n FROM %I.%I WHERE %I IS NOT NULL', c.table_schema, c.table_name, c.column_name), false, true, '')))[1]::text::bigint > 0
    THEN 'data guardada como texto AAAAMMDD'
    WHEN c.data_type IN ('character', 'character varying')
     AND (xpath('/row/n/text()', query_to_xml(format(
          'SELECT COUNT(DISTINCT %I) AS n FROM %I.%I', c.column_name, c.table_schema, c.table_name), false, true, '')))[1]::text::bigint BETWEEN 2 AND 6
    THEN 'provável código de status ou tipo'
  END AS alerta
FROM information_schema.columns c
WHERE c.table_schema = 'public'
ORDER BY c.table_name, c.ordinal_position;
