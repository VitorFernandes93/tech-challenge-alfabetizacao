SELECT
  COUNT(*) AS total_registros,
  COUNT(DISTINCT id_aluno) AS ids_alunos_distintos,
  COUNT(DISTINCT TO_JSON_STRING(STRUCT(
    ano, id_aluno
  ))) AS ano_aluno_distintos,
  COUNT(DISTINCT TO_JSON_STRING(STRUCT(
    ano, id_aluno, id_municipio, id_escola
  ))) AS chave_completa_distinta
FROM `prismatic-fact-512912-r5.silver_stg.alunos`;
