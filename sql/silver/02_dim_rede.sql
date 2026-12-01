-- Tradução oficial dos códigos de rede (vem do dicionário da fonte, não é digitada à mão)
CREATE OR REPLACE TABLE `{project}.silver_stg.dim_rede` AS
SELECT TRIM(chave) AS rede_codigo,
       MIN(valor) AS rede_descricao,
       COUNT(DISTINCT valor) AS n_descricoes
FROM {bronze_dicionario}
WHERE nome_coluna = 'rede' AND id_tabela IN ('alunos', 'municipio', 'uf')
GROUP BY 1;
