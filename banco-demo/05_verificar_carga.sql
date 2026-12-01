-- =====================================================================
-- Verifica se a carga ficou completa. Compare "carregado" com "esperado".
-- Se alguma linha mostrar NAO, rode de novo o arquivo 02 indicado.
-- =====================================================================
SELECT tabela, carregado, esperado, arquivo,
       CASE WHEN carregado = esperado THEN 'OK' ELSE 'NAO' END AS completo
FROM (
  SELECT 'TB_CID' AS tabela, (SELECT COUNT(*) FROM TB_CID) AS carregado, 12 AS esperado, '02a' AS arquivo
  UNION ALL SELECT 'TB_VEND',   (SELECT COUNT(*) FROM TB_VEND),     8, '02a'
  UNION ALL SELECT 'TB_GRU',    (SELECT COUNT(*) FROM TB_GRU),     12, '02a'
  UNION ALL SELECT 'TB_FOR',    (SELECT COUNT(*) FROM TB_FOR),     40, '02a'
  UNION ALL SELECT 'CAD_PROD',  (SELECT COUNT(*) FROM CAD_PROD),  240, '02a'
  UNION ALL SELECT 'TB_CLI',    (SELECT COUNT(*) FROM TB_CLI),    206, '02a'
  UNION ALL SELECT 'TB_PAR',    (SELECT COUNT(*) FROM TB_PAR),     10, '02a'
  UNION ALL SELECT 'MOV_PED',   (SELECT COUNT(*) FROM MOV_PED),  7092, '02b'
  UNION ALL SELECT 'MOV_PEDIT', (SELECT COUNT(*) FROM MOV_PEDIT), 21141, '02b'
  UNION ALL SELECT 'NF_CAB',    (SELECT COUNT(*) FROM NF_CAB),   6797, '02c'
  UNION ALL SELECT 'NF_ITE',    (SELECT COUNT(*) FROM NF_ITE), 20259, '02c'
  UNION ALL SELECT 'CR_TIT',    (SELECT COUNT(*) FROM CR_TIT),  12726, '02d'
  UNION ALL SELECT 'CP_TIT',    (SELECT COUNT(*) FROM CP_TIT),    900, '02d'
) x;
