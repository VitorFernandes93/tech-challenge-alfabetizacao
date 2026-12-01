CREATE OR REPLACE TABLE `{project}.silver_stg.meta_municipio` AS
WITH base AS (
  SELECT ano AS ano_publicacao, LPAD(TRIM(id_municipio), 7, '0') AS id_municipio, TRIM(rede) AS rede_rotulo,
         taxa_alfabetizacao, nivel_alfabetizacao, percentual_participacao,
         meta_alfabetizacao_2024, meta_alfabetizacao_2025, meta_alfabetizacao_2026, meta_alfabetizacao_2027,
         meta_alfabetizacao_2028, meta_alfabetizacao_2029, meta_alfabetizacao_2030
  FROM {bronze_meta_alfabetizacao_municipio}
), longa AS (
  SELECT * FROM base
  UNPIVOT INCLUDE NULLS (valor_meta FOR ano_meta IN (
    meta_alfabetizacao_2024 AS '2024', meta_alfabetizacao_2025 AS '2025', meta_alfabetizacao_2026 AS '2026',
    meta_alfabetizacao_2027 AS '2027', meta_alfabetizacao_2028 AS '2028', meta_alfabetizacao_2029 AS '2029',
    meta_alfabetizacao_2030 AS '2030'))
)
SELECT l.ano_publicacao, l.id_municipio,
       COALESCE(u.sigla_uf, 'desconhecido') AS sigla_uf,
       COALESCE(m.rede_codigo, 'desconhecido') AS rede_codigo,
       l.rede_rotulo,
       SAFE_CAST(l.ano_meta AS INT64) AS ano_meta,
       l.valor_meta,
       l.taxa_alfabetizacao AS taxa_publicada,
       l.nivel_alfabetizacao,
       l.percentual_participacao
FROM longa l
LEFT JOIN `{project}.silver_stg.dim_rede_rotulo_meta` m ON m.rotulo = l.rede_rotulo
LEFT JOIN `{project}.silver_stg.dim_uf` u ON u.cod_uf = SAFE_CAST(SUBSTR(l.id_municipio, 1, 2) AS INT64);
