WITH registros AS (
  SELECT
    'alunos' AS tabela,
    a.id_municipio,
    a.sigla_uf
  FROM `prismatic-fact-512912-r5.silver_stg.alunos` AS a

  UNION ALL

  SELECT
    'meta_municipio',
    m.id_municipio,
    m.sigla_uf
  FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio` AS m

  UNION ALL

  SELECT
    'resultado_municipio',
    r.id_municipio,
    r.sigla_uf
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio` AS r
),

validacao AS (
  SELECT
    r.tabela,
    r.id_municipio,
    r.sigla_uf,
    uf.cod_uf,
    SAFE_CAST(SUBSTR(r.id_municipio, 1, 2) AS INT64) AS cod_uf_municipio
  FROM registros AS r
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` AS uf
    ON r.sigla_uf = uf.sigla_uf
)

SELECT
  tabela,
  COUNT(*) AS total_registros,
  COUNTIF(
    cod_uf IS NOT NULL
    AND cod_uf_municipio = cod_uf
  ) AS correspondencias,
  COUNTIF(
    cod_uf IS NULL
    OR cod_uf_municipio IS NULL
    OR cod_uf_municipio != cod_uf
  ) AS inconsistencias,
  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(cod_uf IS NOT NULL AND cod_uf_municipio = cod_uf),
      COUNT(*)
    ),
    4
  ) AS taxa_consistencia_pct
FROM validacao
GROUP BY tabela
ORDER BY tabela;
