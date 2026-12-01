SELECT
  'dim_uf' AS tabela,
  COUNT(*) AS total_registros,
  COUNT(DISTINCT sigla_uf) AS chaves_distintas
FROM `prismatic-fact-512912-r5.silver_stg.dim_uf`

UNION ALL

SELECT
  'dim_rede',
  COUNT(*),
  COUNT(DISTINCT rede_codigo)
FROM `prismatic-fact-512912-r5.silver_stg.dim_rede`

UNION ALL

SELECT
  'dim_rede_rotulo_meta',
  COUNT(*),
  COUNT(DISTINCT TO_JSON_STRING(STRUCT(rotulo, rede_codigo)))
FROM `prismatic-fact-512912-r5.silver_stg.dim_rede_rotulo_meta`

ORDER BY tabela;
