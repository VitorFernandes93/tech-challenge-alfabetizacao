-- Gold: histórico das metas de alfabetização por UF.
-- Preserva todas as versões de publicação e anos-alvo.
-- Granularidade: publicação, UF, rede e ano-meta.

CREATE OR REPLACE TABLE `{project}.gold_stg.metas_uf`
PARTITION BY RANGE_BUCKET(ano_meta, GENERATE_ARRAY(2024, 2031, 1))
CLUSTER BY sigla_uf, rede_codigo, ano_publicacao
AS
SELECT
    ano_publicacao,
    sigla_uf,
    rede_codigo,
    rede_rotulo,
    ano_meta,
    valor_meta,
    taxa_publicada,
    percentual_participacao
FROM `{project}.silver.meta_uf`;
