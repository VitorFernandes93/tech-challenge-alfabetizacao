CREATE OR REPLACE TABLE `{project}.silver_stg.resultado_municipio` AS
WITH base AS (
  SELECT ano,
         LPAD(TRIM(id_municipio), 7, '0') AS id_municipio,
         TRIM(serie) AS serie,
         TRIM(rede) AS rede_cod_orig,
         taxa_alfabetizacao, media_portugues,
         proporcao_aluno_nivel_0, proporcao_aluno_nivel_1, proporcao_aluno_nivel_2,
         proporcao_aluno_nivel_3, proporcao_aluno_nivel_4, proporcao_aluno_nivel_5,
         proporcao_aluno_nivel_6, proporcao_aluno_nivel_7, proporcao_aluno_nivel_8
  FROM {bronze_municipio}
)
SELECT b.ano, b.id_municipio,
       COALESCE(u.sigla_uf, 'desconhecido') AS sigla_uf,
       b.serie,
       COALESCE(r.rede_codigo, 'desconhecido') AS rede_codigo,
       COALESCE(r.rede_descricao, 'desconhecido') AS rede_descricao,
       b.taxa_alfabetizacao, b.media_portugues,
       b.proporcao_aluno_nivel_0, b.proporcao_aluno_nivel_1, b.proporcao_aluno_nivel_2,
       b.proporcao_aluno_nivel_3, b.proporcao_aluno_nivel_4, b.proporcao_aluno_nivel_5,
       b.proporcao_aluno_nivel_6, b.proporcao_aluno_nivel_7, b.proporcao_aluno_nivel_8
FROM base b
LEFT JOIN `{project}.silver_stg.dim_rede` r ON r.rede_codigo = b.rede_cod_orig
LEFT JOIN `{project}.silver_stg.dim_uf` u ON u.cod_uf = SAFE_CAST(SUBSTR(b.id_municipio, 1, 2) AS INT64);
