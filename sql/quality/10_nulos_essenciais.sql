SELECT 'alunos' AS tabela, 'id_aluno' AS coluna,
       COUNTIF(id_aluno IS NULL) AS nulos, COUNT(*) AS total
FROM `prismatic-fact-512912-r5.silver_stg.alunos`

UNION ALL
SELECT 'alunos', 'id_municipio',
       COUNTIF(id_municipio IS NULL), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.alunos`

UNION ALL
SELECT 'alunos', 'sigla_uf',
       COUNTIF(sigla_uf IS NULL), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.alunos`

UNION ALL
SELECT 'alunos', 'rede_codigo',
       COUNTIF(rede_codigo IS NULL), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.alunos`

UNION ALL
SELECT 'meta_municipio', 'id_municipio',
       COUNTIF(id_municipio IS NULL), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio`

UNION ALL
SELECT 'meta_municipio', 'sigla_uf',
       COUNTIF(sigla_uf IS NULL), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio`

UNION ALL
SELECT 'resultado_municipio', 'id_municipio',
       COUNTIF(id_municipio IS NULL), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio`

UNION ALL
SELECT 'resultado_municipio', 'sigla_uf',
       COUNTIF(sigla_uf IS NULL), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio`

ORDER BY tabela, coluna;
