-- Gold: indicadores oficiais de alfabetização por UF.
-- Preserva os valores publicados na camada Silver.
-- Granularidade: ano, UF, série e rede.

CREATE OR REPLACE TABLE `{project}.gold_stg.indicadores_uf`
PARTITION BY RANGE_BUCKET(ano, GENERATE_ARRAY(2023, 2031, 1))
CLUSTER BY sigla_uf, rede_codigo
AS
SELECT
    ano,
    sigla_uf,
    serie,
    rede_codigo,
    rede_descricao,
    taxa_alfabetizacao,
    media_portugues,
    proporcao_aluno_nivel_0,
    proporcao_aluno_nivel_1,
    proporcao_aluno_nivel_2,
    proporcao_aluno_nivel_3,
    proporcao_aluno_nivel_4,
    proporcao_aluno_nivel_5,
    proporcao_aluno_nivel_6,
    proporcao_aluno_nivel_7,
    proporcao_aluno_nivel_8
FROM `{project}.silver.resultado_uf`;
