WITH resultados AS (

  SELECT
    'resultado_municipio -> dim_uf' AS relacionamento,
    COUNT(*) AS total,
    COUNTIF(uf.sigla_uf IS NOT NULL) AS correspondencias
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio` AS origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` AS uf
    ON origem.sigla_uf = uf.sigla_uf

  UNION ALL

  SELECT
    'resultado_municipio -> dim_rede',
    COUNT(*),
    COUNTIF(rede.rede_codigo IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio` AS origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede` AS rede
    ON origem.rede_codigo = rede.rede_codigo

  UNION ALL

  SELECT
    'resultado_uf -> dim_uf',
    COUNT(*),
    COUNTIF(uf.sigla_uf IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_uf` AS origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` AS uf
    ON origem.sigla_uf = uf.sigla_uf

  UNION ALL

  SELECT
    'resultado_uf -> dim_rede',
    COUNT(*),
    COUNTIF(rede.rede_codigo IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_uf` AS origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede` AS rede
    ON origem.rede_codigo = rede.rede_codigo

  UNION ALL

  SELECT
    'meta_brasil -> dim_rede_rotulo_meta',
    COUNT(*),
    COUNTIF(dim.rotulo IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_brasil` AS origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede_rotulo_meta` AS dim
    ON origem.rede_rotulo = dim.rotulo
   AND origem.rede_codigo = dim.rede_codigo

  UNION ALL

  SELECT
    'meta_uf -> dim_rede_rotulo_meta',
    COUNT(*),
    COUNTIF(dim.rotulo IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_uf` AS origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede_rotulo_meta` AS dim
    ON origem.rede_rotulo = dim.rotulo
   AND origem.rede_codigo = dim.rede_codigo

  UNION ALL

  SELECT
    'meta_uf -> dim_uf',
    COUNT(*),
    COUNTIF(uf.sigla_uf IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_uf` AS origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` AS uf
    ON origem.sigla_uf = uf.sigla_uf

  UNION ALL

  SELECT
    'meta_municipio -> dim_rede_rotulo_meta',
    COUNT(*),
    COUNTIF(dim.rotulo IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio` AS origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede_rotulo_meta` AS dim
    ON origem.rede_rotulo = dim.rotulo
   AND origem.rede_codigo = dim.rede_codigo

  UNION ALL

  SELECT
    'meta_municipio -> dim_uf',
    COUNT(*),
    COUNTIF(uf.sigla_uf IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio` AS origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` AS uf
    ON origem.sigla_uf = uf.sigla_uf
)

SELECT
  relacionamento,
  total,
  correspondencias,
  total - correspondencias AS sem_correspondencia,
  ROUND(100 * SAFE_DIVIDE(correspondencias, total), 4)
    AS taxa_correspondencia_pct
FROM resultados
ORDER BY relacionamento;
