-- =====================================================================
-- Consultas de conferência das 11 perguntas do protótipo.
-- Faturamento = notas fiscais normais (real). Pedido = planejado.
-- É o gabarito: a resposta do agente de IA tem que bater com estas.
-- Data de referência fixa: 01/12/2026 (a mesma dos dados fictícios).
-- Rode como ia_leitura (usa as visões e o id_doc). Uma consulta por vez (selecione o bloco e execute) na sua ferramenta.
-- =====================================================================

-- 1. Clientes com títulos vencidos há mais de 30 dias, e quanto cada um deve
SELECT c.ID_DOC, MIN(TRIM(c.NM_CLI)) AS cliente, COUNT(*) AS titulos,
       SUM(t.VL_TIT) AS valor_vencido,
       MAX(DATE '2026-12-01' - TO_DATE(t.DT_VEN, 'YYYYMMDD')) AS maior_atraso_dias
FROM CR_TIT t JOIN TB_CLI c ON c.CD_CLI = t.CD_CLI
WHERE t.ST_TIT = 'A'
  AND TO_DATE(t.DT_VEN, 'YYYYMMDD') < DATE '2026-12-01' - 30
GROUP BY c.ID_DOC
ORDER BY valor_vencido DESC;

-- 2. Quanto vou receber nos próximos 15 dias (01/12 a 15/12)
SELECT COUNT(*) AS titulos, SUM(VL_TIT) AS a_receber
FROM CR_TIT
WHERE ST_TIT = 'A'
  AND TO_DATE(DT_VEN, 'YYYYMMDD') BETWEEN DATE '2026-12-01' AND DATE '2026-12-01' + 14;

-- 3. Quanto tenho a pagar nesta semana (01/12 a 07/12/2026)
SELECT COUNT(*) AS titulos, SUM(VL_TIT) AS a_pagar
FROM CP_TIT
WHERE ST_TIT = 'A' AND DT_VEN BETWEEN DATE '2026-12-01' AND DATE '2026-12-07';

-- 4. Os 10 produtos mais vendidos no mês passado (novembro/2026), por valor faturado
SELECT p.CD_PRO, p.DS_PRO, SUM(i.QT_ITE) AS quantidade, SUM(i.VL_TOT) AS valor
FROM NF_ITE i
JOIN NF_CAB n ON n.NR_NF = i.NR_NF AND n.NR_SERIE = i.NR_SERIE
JOIN CAD_PROD p ON p.CD_PRO = i.CD_PRO
WHERE n.ST_NF = 'N' AND n.DT_EMI >= DATE '2026-11-01' AND n.DT_EMI < DATE '2026-12-01'
GROUP BY p.CD_PRO, p.DS_PRO
ORDER BY valor DESC
LIMIT 10;

-- 5. Produtos ativos com estoque abaixo do mínimo
SELECT CD_PRO, DS_PRO, QT_EST, QT_MIN
FROM CAD_PROD
WHERE FL_ATIVO = 'S' AND QT_EST < QT_MIN
ORDER BY (QT_MIN - QT_EST) DESC;

-- 6. Faturamento e comissão por vendedor no trimestre (set a nov/2026), pelas notas
SELECT v.NM_VEND, COUNT(*) AS notas, SUM(n.VL_TOT) AS faturamento,
       ROUND(SUM(n.VL_TOT) * v.PC_COMIS / 100, 2) AS comissao
FROM NF_CAB n
JOIN MOV_PED m ON m.NR_PED = n.NR_PED
JOIN TB_VEND v ON v.CD_VEND = m.CD_VEND
WHERE n.ST_NF = 'N' AND n.DT_EMI >= DATE '2026-09-01' AND n.DT_EMI < DATE '2026-12-01'
GROUP BY v.NM_VEND, v.PC_COMIS
ORDER BY faturamento DESC;

-- 7. Ticket médio por nota: 2026 (até nov) comparado a 2025 (mesmo período)
SELECT EXTRACT(YEAR FROM DT_EMI) AS ano, COUNT(*) AS notas,
       ROUND(AVG(VL_TOT), 2) AS ticket_medio
FROM NF_CAB
WHERE ST_NF = 'N'
  AND ((DT_EMI >= DATE '2025-01-01' AND DT_EMI < DATE '2025-12-01')
    OR (DT_EMI >= DATE '2026-01-01' AND DT_EMI < DATE '2026-12-01'))
GROUP BY 1 ORDER BY 1;

-- 8. Clientes ativos que não compram há mais de 90 dias
SELECT c.ID_DOC, MIN(TRIM(c.NM_CLI)) AS cliente, MAX(n.DT_EMI) AS ultima_compra,
       DATE '2026-12-01' - MAX(n.DT_EMI) AS dias_sem_comprar
FROM TB_CLI c JOIN NF_CAB n ON n.CD_CLI = c.CD_CLI AND n.ST_NF = 'N'
WHERE c.FL_ATIVO = 'S'
GROUP BY c.ID_DOC
HAVING MAX(n.DT_EMI) < DATE '2026-12-01' - 90
ORDER BY ultima_compra;

-- 9. Margem por grupo de produto em 2026 (até nov), pelas notas, sobre o custo de cadastro
SELECT g.DS_GRU, SUM(i.VL_TOT) AS venda, SUM(i.QT_ITE * p.VL_CUS) AS custo,
       ROUND((SUM(i.VL_TOT) - SUM(i.QT_ITE * p.VL_CUS)) / SUM(i.VL_TOT) * 100, 1) AS margem_pct
FROM NF_ITE i
JOIN NF_CAB n ON n.NR_NF = i.NR_NF AND n.NR_SERIE = i.NR_SERIE
JOIN CAD_PROD p ON p.CD_PRO = i.CD_PRO
JOIN TB_GRU g ON g.CD_GRU = p.CD_GRU
WHERE n.ST_NF = 'N' AND n.DT_EMI >= DATE '2026-01-01' AND n.DT_EMI < DATE '2026-12-01'
GROUP BY g.DS_GRU
ORDER BY margem_pct DESC;

-- 10. ICMS das notas de novembro/2026, por CFOP (notas normais)
SELECT CD_CFOP, COUNT(*) AS notas, SUM(VL_PROD) AS valor_produtos, SUM(VL_ICMS) AS icms
FROM NF_CAB
WHERE ST_NF = 'N' AND DT_EMI >= DATE '2026-11-01' AND DT_EMI < DATE '2026-12-01'
GROUP BY CD_CFOP ORDER BY CD_CFOP;

-- 11. Real x Planejado por mês, de junho a novembro/2026
SELECT TO_CHAR(m.mes, 'YYYY-MM') AS mes, m.planejado, COALESCE(r.real, 0) AS real,
       ROUND(COALESCE(r.real, 0) / m.planejado * 100, 1) AS realizado_pct
FROM (SELECT DATE_TRUNC('month', DT_EMI) AS mes, SUM(VL_TOT) AS planejado
      FROM MOV_PED WHERE ST_PED IN ('A', 'F')
        AND DT_EMI >= DATE '2026-06-01' AND DT_EMI < DATE '2026-12-01'
      GROUP BY 1) m
LEFT JOIN (SELECT DATE_TRUNC('month', DT_EMI) AS mes, SUM(VL_TOT) AS real
           FROM NF_CAB WHERE ST_NF = 'N'
             AND DT_EMI >= DATE '2026-06-01' AND DT_EMI < DATE '2026-12-01'
           GROUP BY 1) r ON r.mes = m.mes
ORDER BY 1;
