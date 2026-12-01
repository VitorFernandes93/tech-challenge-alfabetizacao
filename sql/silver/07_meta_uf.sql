CREATE OR REPLACE TABLE `{project}.silver_stg.meta_uf` AS
WITH base AS (
  SELECT ano AS ano_publicacao, UPPER(TRIM(sigla_uf)) AS sigla_uf_orig, TRIM(rede) AS rede_rotulo,
         taxa_alfabetizacao, percentual_participacao,
         meta_alfabetizacao_2024, meta_alfabetizacao_2025, meta_alfabetizacao_2026, meta_alfabetizacao_2027,
         meta_alfabetizacao_2028, meta_alfabetizacao_2029, meta_alfabetizacao_2030
  FROM {bronze_meta_alfabetizacao_uf}
), longa AS (
  SELECT * FROM base
  UNPIVOT INCLUDE NULLS (valor_meta FOR ano_meta IN (
    meta_alfabetizacao_2024 AS '2024', meta_alfabetizacao_2025 AS '2025', meta_alfabetizacao_2026 AS '2026',
    meta_alfabetizacao_2027 AS '2027', meta_alfabetizacao_2028 AS '2028', meta_alfabetizacao_2029 AS '2029',
    meta_alfabetizacao_2030 AS '2030'))
)
SELECT l.ano_publicacao,
       COALESCE(u.sigla_uf, 'desconhecido') AS sigla_uf,
       COALESCE(m.rede_codigo, 'desconhecido') AS rede_codigo,
       l.rede_rotulo,
       SAFE_CAST(l.ano_meta AS INT64) AS ano_meta,
       l.valor_meta,
       l.taxa_alfabetizacao AS taxa_publicada,
       l.percentual_participacao
FROM longa l
LEFT JOIN `{project}.silver_stg.dim_rede_rotulo_meta` m ON m.rotulo = l.rede_rotulo
LEFT JOIN `{project}.silver_stg.dim_uf` u ON u.sigla_uf = l.sigla_uf_orig;
