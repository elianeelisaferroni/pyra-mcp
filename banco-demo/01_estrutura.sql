-- =====================================================================
-- Banco de demonstração: ERP antigo típico (distribuidora fictícia de
-- materiais de construção). Estilo de sistema Delphi migrado para
-- PostgreSQL: nomes abreviados, status em letras, algumas datas como
-- texto 'AAAAMMDD', sem chaves estrangeiras declaradas.
-- Todos os dados são fictícios.
-- Uso: psql -d erp_demo -f 01_estrutura.sql
-- =====================================================================

DROP TABLE IF EXISTS NF_ITE, NF_CAB, CP_TIT, CR_TIT, MOV_PEDIT, MOV_PED,
  CAD_PROD, TB_GRU, TB_VEND, TB_FOR, TB_CLI, TB_CID, TB_PAR CASCADE;

CREATE TABLE TB_CID (
  CD_CID   INTEGER PRIMARY KEY,
  NM_CID   VARCHAR(40),
  SG_UF    CHAR(2),
  CD_IBGE  CHAR(7)
);

CREATE TABLE TB_CLI (
  CD_CLI      INTEGER PRIMARY KEY,
  NM_CLI      VARCHAR(60),
  NM_FANT     VARCHAR(40),
  TP_PES      CHAR(1),          -- F / J
  NR_CPFCNPJ  VARCHAR(18),
  NR_FONE     VARCHAR(15),
  DS_EMAIL    VARCHAR(60),
  DS_END      VARCHAR(60),
  CD_CID      INTEGER,
  VL_LIMCRED  NUMERIC(12,2),
  FL_ATIVO    CHAR(1),          -- S / N
  DT_CAD      CHAR(8)           -- AAAAMMDD
);

CREATE TABLE TB_FOR (
  CD_FOR    INTEGER PRIMARY KEY,
  NM_FOR    VARCHAR(60),
  NR_CNPJ   VARCHAR(18),
  NR_FONE   VARCHAR(15),
  CD_CID    INTEGER,
  FL_ATIVO  CHAR(1)
);

CREATE TABLE TB_VEND (
  CD_VEND   INTEGER PRIMARY KEY,
  NM_VEND   VARCHAR(40),
  PC_COMIS  NUMERIC(5,2),
  FL_ATIVO  CHAR(1)
);

CREATE TABLE TB_GRU (
  CD_GRU  INTEGER PRIMARY KEY,
  DS_GRU  VARCHAR(30)
);

CREATE TABLE CAD_PROD (
  CD_PRO    INTEGER PRIMARY KEY,
  DS_PRO    VARCHAR(60),
  CD_GRU    INTEGER,
  DS_UN     VARCHAR(3),
  VL_CUS    NUMERIC(12,2),
  VL_VEN    NUMERIC(12,2),
  QT_EST    NUMERIC(12,2),
  QT_MIN    NUMERIC(12,2),
  CD_NCM    CHAR(8),
  CD_FOR    INTEGER,
  FL_ATIVO  CHAR(1)
);

CREATE TABLE MOV_PED (
  NR_PED   INTEGER PRIMARY KEY,
  CD_CLI   INTEGER,
  CD_VEND  INTEGER,
  DT_EMI   DATE,
  CD_CPG   CHAR(3),               -- condição de pagamento: 001 à vista, 002 30/60, 003 30/60/90
  VL_DESC  NUMERIC(12,2),
  VL_TOT   NUMERIC(12,2),
  ST_PED   CHAR(1)                -- A aberto, F faturado, C cancelado
);

CREATE TABLE MOV_PEDIT (
  NR_PED  INTEGER,
  NR_ITE  INTEGER,
  CD_PRO  INTEGER,
  QT_ITE  NUMERIC(12,2),
  VL_UNI  NUMERIC(12,2),
  VL_TOT  NUMERIC(12,2),
  PRIMARY KEY (NR_PED, NR_ITE)
);

CREATE TABLE CR_TIT (
  NR_TIT   INTEGER,
  NR_PARC  INTEGER,
  CD_CLI   INTEGER,
  NR_PED   INTEGER,
  DT_EMI   DATE,
  DT_VEN   CHAR(8),               -- AAAAMMDD
  DT_PAG   CHAR(8),               -- AAAAMMDD, nulo se não pago
  VL_TIT   NUMERIC(12,2),
  VL_PAG   NUMERIC(12,2),
  VL_JUR   NUMERIC(12,2),
  ST_TIT   CHAR(1),               -- A aberto, P pago, C cancelado
  PRIMARY KEY (NR_TIT, NR_PARC)
);

CREATE TABLE CP_TIT (
  NR_TIT   INTEGER,
  NR_PARC  INTEGER,
  CD_FOR   INTEGER,
  DS_HIST  VARCHAR(60),
  DT_VEN   DATE,
  DT_PAG   DATE,
  VL_TIT   NUMERIC(12,2),
  VL_PAG   NUMERIC(12,2),
  ST_TIT   CHAR(1),               -- A aberto, P pago
  PRIMARY KEY (NR_TIT, NR_PARC)
);

CREATE TABLE NF_CAB (
  NR_NF     INTEGER,
  NR_SERIE  CHAR(3),
  NR_PED    INTEGER,
  CD_CLI    INTEGER,
  DT_EMI    DATE,
  CD_CFOP   CHAR(4),
  VL_PROD   NUMERIC(12,2),
  VL_ICMS   NUMERIC(12,2),
  VL_TOT    NUMERIC(12,2),
  ST_NF     CHAR(1),              -- N normal, C cancelada
  PRIMARY KEY (NR_NF, NR_SERIE)
);

CREATE TABLE NF_ITE (
  NR_NF     INTEGER,
  NR_SERIE  CHAR(3),
  NR_ITE    INTEGER,
  CD_PRO    INTEGER,
  QT_ITE    NUMERIC(12,2),
  VL_UNI    NUMERIC(12,2),
  VL_TOT    NUMERIC(12,2),
  PC_ICMS   NUMERIC(5,2),
  VL_ICMS   NUMERIC(12,2),
  PRIMARY KEY (NR_NF, NR_SERIE, NR_ITE)
);

CREATE TABLE TB_PAR (
  CD_PAR  VARCHAR(10) PRIMARY KEY,
  VL_PAR  VARCHAR(40)
);
