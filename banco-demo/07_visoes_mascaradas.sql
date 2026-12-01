-- =====================================================================
-- Visões mascaradas: o usuário da IA (ia_leitura) deixa de enxergar as
-- tabelas originais e passa a ver só "visões" no schema ia, com os
-- campos sensíveis já mascarados DENTRO do banco. Nenhuma consulta,
-- por mais esperta, consegue ler CPF, CNPJ, telefone, e-mail ou endereço.
-- Rode como superusuário, depois do 03_usuario_leitura.sql.
-- Uso: psql -U postgres -d erp_demo -f 07_visoes_mascaradas.sql
-- Pode rodar de novo: recria as visões.
-- =====================================================================

CREATE SCHEMA IF NOT EXISTS ia;

-- Funções de máscara
CREATE OR REPLACE FUNCTION ia.mascara_doc(v text) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE
    WHEN v IS NULL THEN NULL
    WHEN length(v) = 14 THEN '***.' || substr(v, 5, 7) || '-**'                       -- CPF  ***.385.507-**
    WHEN length(v) = 18 THEN substr(v, 1, 2) || '.***.***/' || substr(v, 12, 4) || '-**' -- CNPJ 00.***.***/0001-**
    ELSE '***' END $$;

CREATE OR REPLACE FUNCTION ia.mascara_fone(v text) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE WHEN v IS NULL THEN NULL ELSE left(v, 5) || '*****-' || right(v, 4) END $$;  -- (11) *****-4358

CREATE OR REPLACE FUNCTION ia.mascara_email(v text) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE WHEN v IS NULL OR position('@' in v) = 0 THEN NULL
         ELSE left(v, 1) || '***@' || split_part(v, '@', 2) END $$;                       -- a***@gmail.com

-- Visões com os campos sensíveis mascarados
CREATE OR REPLACE VIEW ia.tb_cli AS
  SELECT cd_cli, nm_cli, nm_fant, tp_pes,
         ia.mascara_doc(nr_cpfcnpj) AS nr_cpfcnpj,
         ia.mascara_fone(nr_fone)   AS nr_fone,
         ia.mascara_email(ds_email) AS ds_email,
         '(endereço oculto)'::varchar(60) AS ds_end,
         cd_cid, vl_limcred, fl_ativo, dt_cad,
         -- Chave para achar cadastros duplicados sem revelar o documento:
         -- mesmo CPF/CNPJ = mesmo id_doc. É só uma posição, não dá para voltar ao documento.
         dense_rank() OVER (ORDER BY md5(nr_cpfcnpj)) AS id_doc
  FROM public.tb_cli;

CREATE OR REPLACE VIEW ia.tb_for AS
  SELECT cd_for, nm_for,
         ia.mascara_doc(nr_cnpj)  AS nr_cnpj,
         ia.mascara_fone(nr_fone) AS nr_fone,
         cd_cid, fl_ativo,
         dense_rank() OVER (ORDER BY md5(nr_cnpj)) AS id_doc
  FROM public.tb_for;

-- Visões sem dado sensível: espelho da tabela original
CREATE OR REPLACE VIEW ia.tb_cid    AS SELECT * FROM public.tb_cid;
CREATE OR REPLACE VIEW ia.tb_vend   AS SELECT * FROM public.tb_vend;
CREATE OR REPLACE VIEW ia.tb_gru    AS SELECT * FROM public.tb_gru;
CREATE OR REPLACE VIEW ia.cad_prod  AS SELECT * FROM public.cad_prod;
CREATE OR REPLACE VIEW ia.mov_ped   AS SELECT * FROM public.mov_ped;
CREATE OR REPLACE VIEW ia.mov_pedit AS SELECT * FROM public.mov_pedit;
CREATE OR REPLACE VIEW ia.nf_cab    AS SELECT * FROM public.nf_cab;
CREATE OR REPLACE VIEW ia.nf_ite    AS SELECT * FROM public.nf_ite;
CREATE OR REPLACE VIEW ia.cr_tit    AS SELECT * FROM public.cr_tit;
CREATE OR REPLACE VIEW ia.cp_tit    AS SELECT * FROM public.cp_tit;
CREATE OR REPLACE VIEW ia.tb_par    AS SELECT * FROM public.tb_par;

-- O usuário da IA perde o acesso às tabelas originais...
REVOKE SELECT ON ALL TABLES IN SCHEMA public FROM ia_leitura;
ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE SELECT ON TABLES FROM ia_leitura;
-- ...e ganha acesso só às visões do schema ia.
GRANT USAGE ON SCHEMA ia TO ia_leitura;
GRANT SELECT ON ALL TABLES IN SCHEMA ia TO ia_leitura;
-- Sem escrever schema: consultas como "SELECT * FROM tb_cli" já caem na visão.
ALTER ROLE ia_leitura SET search_path = ia;
