SELECT 'alunos' AS tabela, 'codigo_alfabetizado_invalido' AS verificacao,
  COUNTIF(alfabetizado_cod IS NOT NULL AND alfabetizado_cod NOT IN ('0','1')) AS registros_afetados,
  COUNT(*) AS total_registros
FROM `prismatic-fact-512912-r5.silver_stg.alunos`

UNION ALL
SELECT 'alunos', 'codigo_presenca_invalido',
  COUNTIF(presenca_cod IS NOT NULL AND presenca_cod NOT IN ('0','1')), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.alunos`

UNION ALL
SELECT 'alunos', 'codigo_caderno_invalido',
  COUNTIF(caderno_cod IS NOT NULL AND caderno_cod NOT IN ('0','1')), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.alunos`

UNION ALL
SELECT 'alunos', 'peso_negativo',
  COUNTIF(peso_aluno < 0), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.alunos`

UNION ALL
SELECT 'resultado_municipio', 'taxa_fora_intervalo_0_100',
  COUNTIF(taxa_alfabetizacao < 0 OR taxa_alfabetizacao > 100), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio`

UNION ALL
SELECT 'resultado_uf', 'taxa_fora_intervalo_0_100',
  COUNTIF(taxa_alfabetizacao < 0 OR taxa_alfabetizacao > 100), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.resultado_uf`

UNION ALL
SELECT 'meta_municipio', 'valor_meta_fora_intervalo_0_100',
  COUNTIF(valor_meta < 0 OR valor_meta > 100), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio`

UNION ALL
SELECT 'meta_uf', 'valor_meta_fora_intervalo_0_100',
  COUNTIF(valor_meta < 0 OR valor_meta > 100), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.meta_uf`

UNION ALL
SELECT 'meta_brasil', 'valor_meta_fora_intervalo_0_100',
  COUNTIF(valor_meta < 0 OR valor_meta > 100), COUNT(*)
FROM `prismatic-fact-512912-r5.silver_stg.meta_brasil`

ORDER BY tabela, verificacao;
