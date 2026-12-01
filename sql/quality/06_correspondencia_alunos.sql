WITH total AS (
  SELECT
    COUNT(*) AS total_registros,
    COUNTIF(uf.sigla_uf IS NOT NULL) AS correspondencias_uf,
    COUNTIF(rede.rede_codigo IS NOT NULL) AS correspondencias_rede
  FROM `prismatic-fact-512912-r5.silver_stg.alunos` AS a
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` AS uf
    ON a.sigla_uf = uf.sigla_uf
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede` AS rede
    ON a.rede_codigo = rede.rede_codigo
)

SELECT
  'alunos -> dim_uf' AS relacionamento,
  total_registros,
  correspondencias_uf,
  total_registros - correspondencias_uf AS sem_correspondencia,
  ROUND(100 * SAFE_DIVIDE(correspondencias_uf, total_registros), 4)
    AS taxa_correspondencia_pct
FROM total

UNION ALL

SELECT
  'alunos -> dim_rede',
  total_registros,
  correspondencias_rede,
  total_registros - correspondencias_rede,
  ROUND(100 * SAFE_DIVIDE(correspondencias_rede, total_registros), 4)
FROM total;
