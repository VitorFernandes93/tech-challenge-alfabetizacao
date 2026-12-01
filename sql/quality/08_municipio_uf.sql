WITH municipios AS (
  SELECT DISTINCT
    id_municipio,
    SAFE_CAST(SUBSTR(id_municipio, 1, 2) AS INT64) AS cod_uf_extraido
  FROM `prismatic-fact-512912-r5.bronze.municipio`
)

SELECT
  uf.cod_uf,
  uf.sigla_uf,
  COUNT(m.id_municipio) AS municipios_identificados,
  COUNTIF(m.id_municipio IS NOT NULL) AS correspondencias_prefixo
FROM `prismatic-fact-512912-r5.silver_stg.dim_uf` AS uf
LEFT JOIN municipios AS m
  ON m.cod_uf_extraido = uf.cod_uf
GROUP BY uf.cod_uf, uf.sigla_uf
ORDER BY uf.cod_uf;
