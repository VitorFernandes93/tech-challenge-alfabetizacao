-- Gold: histórico das metas de alfabetização por município.
-- Preserva todas as versões de publicação e anos-alvo.
-- Granularidade: publicação, município, rede e ano-meta.

CREATE OR REPLACE TABLE `{project}.gold_stg.metas_municipio`
PARTITION BY RANGE_BUCKET(ano_meta, GENERATE_ARRAY(2024, 2031, 1))
CLUSTER BY id_municipio, rede_codigo, ano_publicacao
AS
SELECT
    ano_publicacao,
    id_municipio,
    sigla_uf,
    rede_codigo,
    rede_rotulo,
    ano_meta,
    valor_meta,
    taxa_publicada,
    nivel_alfabetizacao,
    percentual_participacao
FROM `{project}.silver.meta_municipio`;
