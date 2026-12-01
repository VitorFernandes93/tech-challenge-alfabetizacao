-- Particionada por ano e agrupada por município: filtros por ano/município leem só o necessário.
-- Nulos de proficiência e peso são PRESERVADOS (alunos ausentes ou com prova não preenchida).
CREATE OR REPLACE TABLE `{project}.silver_stg.alunos`
PARTITION BY RANGE_BUCKET(ano, GENERATE_ARRAY(2023, 2031, 1))
CLUSTER BY id_municipio AS
WITH base AS (
  SELECT ano,
         LPAD(TRIM(id_municipio), 7, '0') AS id_municipio,
         TRIM(id_escola) AS id_escola,
         id_aluno,
         TRIM(serie) AS serie,
         TRIM(rede) AS rede_cod_orig,
         TRIM(presenca) AS presenca_cod,
         TRIM(preenchimento_caderno) AS caderno_cod,
         TRIM(alfabetizado) AS alfabetizado_cod,
         proficiencia, peso_aluno
  FROM {bronze_alunos}
), tipado AS (
  SELECT b.*,
         COALESCE(r.rede_codigo, 'desconhecido') AS rede_codigo,
         COALESCE(u.sigla_uf, 'desconhecido') AS sigla_uf,
         -- código fora de 0/1 vira NULL (nunca "falso" por padrão) e é barrado pela regra de qualidade
         CASE b.presenca_cod WHEN '1' THEN TRUE WHEN '0' THEN FALSE END AS presente,
         CASE b.caderno_cod WHEN '1' THEN TRUE WHEN '0' THEN FALSE END AS caderno_preenchido,
         CASE b.alfabetizado_cod WHEN '1' THEN TRUE WHEN '0' THEN FALSE END AS alfabetizado
  FROM base b
  LEFT JOIN `{project}.silver_stg.dim_rede` r ON r.rede_codigo = b.rede_cod_orig
  LEFT JOIN `{project}.silver_stg.dim_uf` u ON u.cod_uf = SAFE_CAST(SUBSTR(b.id_municipio, 1, 2) AS INT64)
)
SELECT ano, id_municipio, sigla_uf, id_escola, id_aluno, serie, rede_codigo,
       presenca_cod, caderno_cod, alfabetizado_cod,
       presente, caderno_preenchido, alfabetizado,
       (presente AND caderno_preenchido) AS avaliado,
       -- escopo da meta: rede 5 = estadual (2) + municipal (3); privada (4) e federal (1) ficam marcadas fora
       rede_codigo IN ('2', '3') AS em_escopo_meta,
       proficiencia, peso_aluno
FROM tipado;
