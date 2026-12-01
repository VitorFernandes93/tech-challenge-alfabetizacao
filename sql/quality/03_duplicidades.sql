SELECT 'resultado_municipio' AS tabela,
       COUNT(*) AS total_registros,
       COUNT(DISTINCT TO_JSON_STRING(STRUCT(
         ano, id_municipio, serie, rede_codigo
       ))) AS chaves_distintas
FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio`

UNION ALL

SELECT 'resultado_uf',
       COUNT(*),
       COUNT(DISTINCT TO_JSON_STRING(STRUCT(
         ano, sigla_uf, serie, rede_codigo
       )))
FROM `prismatic-fact-512912-r5.silver_stg.resultado_uf`

UNION ALL

SELECT 'meta_municipio',
       COUNT(*),
       COUNT(DISTINCT TO_JSON_STRING(STRUCT(
         ano_publicacao, id_municipio, rede_codigo, ano_meta
       )))
FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio`

UNION ALL

SELECT 'meta_uf',
       COUNT(*),
       COUNT(DISTINCT TO_JSON_STRING(STRUCT(
         ano_publicacao, sigla_uf, rede_codigo, ano_meta
       )))
FROM `prismatic-fact-512912-r5.silver_stg.meta_uf`

UNION ALL

SELECT 'meta_brasil',
       COUNT(*),
       COUNT(DISTINCT TO_JSON_STRING(STRUCT(
         ano_publicacao, rede_codigo, ano_meta
       )))
FROM `prismatic-fact-512912-r5.silver_stg.meta_brasil`

ORDER BY tabela;
