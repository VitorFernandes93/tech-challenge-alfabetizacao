-- Gold: histórico das metas nacionais de alfabetização.
-- Preserva todas as versões de publicação e anos-alvo.
-- Granularidade: publicação, rede e ano-meta.

CREATE OR REPLACE TABLE `{project}.gold_stg.metas_brasil`
PARTITION BY RANGE_BUCKET(ano_meta, GENERATE_ARRAY(2024, 2031, 1))
CLUSTER BY rede_codigo, ano_publicacao
AS
SELECT
    ano_publicacao,
    rede_codigo,
    rede_rotulo,
    ano_meta,
    valor_meta,
    taxa_publicada,
    percentual_participacao
FROM `{project}.silver.meta_brasil`;
