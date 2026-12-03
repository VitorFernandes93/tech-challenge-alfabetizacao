-- Quality Gate Gold
-- Todas as verificações são bloqueantes.
-- A comparação de fidelidade é feita nos dois sentidos.

WITH

-- ============================================================
-- Indicadores por UF
-- ============================================================
uf AS (
    SELECT
        (SELECT COUNT(*) FROM `prismatic-fact-512912-r5.gold_stg.indicadores_uf`) AS linhas_gold,
        (SELECT COUNT(*) FROM `prismatic-fact-512912-r5.silver.resultado_uf`) AS linhas_silver,
        (
            SELECT COUNT(*) FROM (
                SELECT ano, sigla_uf, serie, rede_codigo
                FROM `prismatic-fact-512912-r5.gold_stg.indicadores_uf`
                GROUP BY ano, sigla_uf, serie, rede_codigo
                HAVING COUNT(*) > 1
            )
        ) AS duplicadas,
        (
            SELECT COUNTIF(
                ano IS NULL OR sigla_uf IS NULL OR serie IS NULL OR rede_codigo IS NULL
            )
            FROM `prismatic-fact-512912-r5.gold_stg.indicadores_uf`
        ) AS chaves_nulas,
        (
            SELECT COUNTIF(
                taxa_alfabetizacao IS NOT NULL
                AND (taxa_alfabetizacao < 0 OR taxa_alfabetizacao > 100)
            )
            FROM `prismatic-fact-512912-r5.gold_stg.indicadores_uf`
        ) AS dominio_invalido,
        (
            SELECT COUNT(*) FROM (
                (
                    SELECT * FROM `prismatic-fact-512912-r5.gold_stg.indicadores_uf`
                    EXCEPT DISTINCT
                    SELECT * FROM `prismatic-fact-512912-r5.silver.resultado_uf`
                )
                UNION ALL
                (
                    SELECT * FROM `prismatic-fact-512912-r5.silver.resultado_uf`
                    EXCEPT DISTINCT
                    SELECT * FROM `prismatic-fact-512912-r5.gold_stg.indicadores_uf`
                )
            )
        ) AS diferencas
),

-- ============================================================
-- Indicadores por município
-- ============================================================
municipio AS (
    SELECT
        (SELECT COUNT(*) FROM `prismatic-fact-512912-r5.gold_stg.indicadores_municipio`) AS linhas_gold,
        (SELECT COUNT(*) FROM `prismatic-fact-512912-r5.silver.resultado_municipio`) AS linhas_silver,
        (
            SELECT COUNT(*) FROM (
                SELECT ano, id_municipio, serie, rede_codigo
                FROM `prismatic-fact-512912-r5.gold_stg.indicadores_municipio`
                GROUP BY ano, id_municipio, serie, rede_codigo
                HAVING COUNT(*) > 1
            )
        ) AS duplicadas,
        (
            SELECT COUNTIF(
                ano IS NULL OR id_municipio IS NULL OR serie IS NULL OR rede_codigo IS NULL
            )
            FROM `prismatic-fact-512912-r5.gold_stg.indicadores_municipio`
        ) AS chaves_nulas,
        (
            SELECT COUNTIF(
                taxa_alfabetizacao IS NOT NULL
                AND (taxa_alfabetizacao < 0 OR taxa_alfabetizacao > 100)
            )
            FROM `prismatic-fact-512912-r5.gold_stg.indicadores_municipio`
        ) AS dominio_invalido,
        (
            SELECT COUNT(*) FROM (
                (
                    SELECT * FROM `prismatic-fact-512912-r5.gold_stg.indicadores_municipio`
                    EXCEPT DISTINCT
                    SELECT * FROM `prismatic-fact-512912-r5.silver.resultado_municipio`
                )
                UNION ALL
                (
                    SELECT * FROM `prismatic-fact-512912-r5.silver.resultado_municipio`
                    EXCEPT DISTINCT
                    SELECT * FROM `prismatic-fact-512912-r5.gold_stg.indicadores_municipio`
                )
            )
        ) AS diferencas
),

-- ============================================================
-- Metas Brasil
-- ============================================================
brasil AS (
    SELECT
        (SELECT COUNT(*) FROM `prismatic-fact-512912-r5.gold_stg.metas_brasil`) AS linhas_gold,
        (SELECT COUNT(*) FROM `prismatic-fact-512912-r5.silver.meta_brasil`) AS linhas_silver,
        (
            SELECT COUNT(*) FROM (
                SELECT ano_publicacao, rede_codigo, ano_meta
                FROM `prismatic-fact-512912-r5.gold_stg.metas_brasil`
                GROUP BY ano_publicacao, rede_codigo, ano_meta
                HAVING COUNT(*) > 1
            )
        ) AS duplicadas,
        (
            SELECT COUNTIF(
                ano_publicacao IS NULL OR rede_codigo IS NULL OR ano_meta IS NULL
            )
            FROM `prismatic-fact-512912-r5.gold_stg.metas_brasil`
        ) AS chaves_nulas,
        (
            SELECT COUNTIF(
                (valor_meta IS NOT NULL AND (valor_meta < 0 OR valor_meta > 100))
                OR
                (taxa_publicada IS NOT NULL AND (taxa_publicada < 0 OR taxa_publicada > 100))
            )
            FROM `prismatic-fact-512912-r5.gold_stg.metas_brasil`
        ) AS dominio_invalido,
        (
            SELECT COUNT(*) FROM (
                (
                    SELECT * FROM `prismatic-fact-512912-r5.gold_stg.metas_brasil`
                    EXCEPT DISTINCT
                    SELECT * FROM `prismatic-fact-512912-r5.silver.meta_brasil`
                )
                UNION ALL
                (
                    SELECT * FROM `prismatic-fact-512912-r5.silver.meta_brasil`
                    EXCEPT DISTINCT
                    SELECT * FROM `prismatic-fact-512912-r5.gold_stg.metas_brasil`
                )
            )
        ) AS diferencas
),

-- ============================================================
-- Metas por UF
-- ============================================================
metas_uf AS (
    SELECT
        (SELECT COUNT(*) FROM `prismatic-fact-512912-r5.gold_stg.metas_uf`) AS linhas_gold,
        (SELECT COUNT(*) FROM `prismatic-fact-512912-r5.silver.meta_uf`) AS linhas_silver,
        (
            SELECT COUNT(*) FROM (
                SELECT ano_publicacao, sigla_uf, rede_codigo, ano_meta
                FROM `prismatic-fact-512912-r5.gold_stg.metas_uf`
                GROUP BY ano_publicacao, sigla_uf, rede_codigo, ano_meta
                HAVING COUNT(*) > 1
            )
        ) AS duplicadas,
        (
            SELECT COUNTIF(
                ano_publicacao IS NULL OR sigla_uf IS NULL
                OR rede_codigo IS NULL OR ano_meta IS NULL
            )
            FROM `prismatic-fact-512912-r5.gold_stg.metas_uf`
        ) AS chaves_nulas,
        (
            SELECT COUNTIF(
                (valor_meta IS NOT NULL AND (valor_meta < 0 OR valor_meta > 100))
                OR
                (taxa_publicada IS NOT NULL AND (taxa_publicada < 0 OR taxa_publicada > 100))
            )
            FROM `prismatic-fact-512912-r5.gold_stg.metas_uf`
        ) AS dominio_invalido,
        (
            SELECT COUNT(*) FROM (
                (
                    SELECT * FROM `prismatic-fact-512912-r5.gold_stg.metas_uf`
                    EXCEPT DISTINCT
                    SELECT * FROM `prismatic-fact-512912-r5.silver.meta_uf`
                )
                UNION ALL
                (
                    SELECT * FROM `prismatic-fact-512912-r5.silver.meta_uf`
                    EXCEPT DISTINCT
                    SELECT * FROM `prismatic-fact-512912-r5.gold_stg.metas_uf`
                )
            )
        ) AS diferencas
),

-- ============================================================
-- Metas por município
-- ============================================================
metas_municipio AS (
    SELECT
        (SELECT COUNT(*) FROM `prismatic-fact-512912-r5.gold_stg.metas_municipio`) AS linhas_gold,
        (SELECT COUNT(*) FROM `prismatic-fact-512912-r5.silver.meta_municipio`) AS linhas_silver,
        (
            SELECT COUNT(*) FROM (
                SELECT ano_publicacao, id_municipio, rede_codigo, ano_meta
                FROM `prismatic-fact-512912-r5.gold_stg.metas_municipio`
                GROUP BY ano_publicacao, id_municipio, rede_codigo, ano_meta
                HAVING COUNT(*) > 1
            )
        ) AS duplicadas,
        (
            SELECT COUNTIF(
                ano_publicacao IS NULL OR id_municipio IS NULL
                OR rede_codigo IS NULL OR ano_meta IS NULL
            )
            FROM `prismatic-fact-512912-r5.gold_stg.metas_municipio`
        ) AS chaves_nulas,
        (
            SELECT COUNTIF(
                (valor_meta IS NOT NULL AND (valor_meta < 0 OR valor_meta > 100))
                OR
                (taxa_publicada IS NOT NULL AND (taxa_publicada < 0 OR taxa_publicada > 100))
            )
            FROM `prismatic-fact-512912-r5.gold_stg.metas_municipio`
        ) AS dominio_invalido,
        (
            SELECT COUNT(*) FROM (
                (
                    SELECT * FROM `prismatic-fact-512912-r5.gold_stg.metas_municipio`
                    EXCEPT DISTINCT
                    SELECT * FROM `prismatic-fact-512912-r5.silver.meta_municipio`
                )
                UNION ALL
                (
                    SELECT * FROM `prismatic-fact-512912-r5.silver.meta_municipio`
                    EXCEPT DISTINCT
                    SELECT * FROM `prismatic-fact-512912-r5.gold_stg.metas_municipio`
                )
            )
        ) AS diferencas
)

-- ============================================================
-- Resultado padronizado para auditoria
-- ============================================================
SELECT
    'GOLD_IND_UF_CONTAGEM' AS regra_id,
    'indicadores_uf' AS tabela,
    linhas_gold = linhas_silver AS aprovada,
    CAST(linhas_gold AS STRING) AS valor_obtido,
    CAST(linhas_silver AS STRING) AS valor_esperado,
    TRUE AS bloqueante,
    'Contagem Gold deve ser igual à Silver.' AS detalhe
FROM uf

UNION ALL
SELECT
    'GOLD_IND_UF_UNICIDADE', 'indicadores_uf',
    duplicadas = 0,
    CAST(duplicadas AS STRING), '0', TRUE,
    'Chave: ano, sigla_uf, serie, rede_codigo.'
FROM uf

UNION ALL
SELECT
    'GOLD_IND_UF_NULOS', 'indicadores_uf',
    chaves_nulas = 0,
    CAST(chaves_nulas AS STRING), '0', TRUE,
    'Colunas-chave não podem ser nulas.'
FROM uf

UNION ALL
SELECT
    'GOLD_IND_UF_DOMINIO', 'indicadores_uf',
    dominio_invalido = 0,
    CAST(dominio_invalido AS STRING), '0', TRUE,
    'taxa_alfabetizacao deve estar entre 0 e 100.'
FROM uf

UNION ALL
SELECT
    'GOLD_IND_UF_FIDELIDADE', 'indicadores_uf',
    diferencas = 0,
    CAST(diferencas AS STRING), '0', TRUE,
    'Comparação integral Gold versus Silver.'
FROM uf

UNION ALL
SELECT
    'GOLD_IND_MUN_CONTAGEM', 'indicadores_municipio',
    linhas_gold = linhas_silver,
    CAST(linhas_gold AS STRING), CAST(linhas_silver AS STRING), TRUE,
    'Contagem Gold deve ser igual à Silver.'
FROM municipio

UNION ALL
SELECT
    'GOLD_IND_MUN_UNICIDADE', 'indicadores_municipio',
    duplicadas = 0,
    CAST(duplicadas AS STRING), '0', TRUE,
    'Chave: ano, id_municipio, serie, rede_codigo.'
FROM municipio

UNION ALL
SELECT
    'GOLD_IND_MUN_NULOS', 'indicadores_municipio',
    chaves_nulas = 0,
    CAST(chaves_nulas AS STRING), '0', TRUE,
    'Colunas-chave não podem ser nulas.'
FROM municipio

UNION ALL
SELECT
    'GOLD_IND_MUN_DOMINIO', 'indicadores_municipio',
    dominio_invalido = 0,
    CAST(dominio_invalido AS STRING), '0', TRUE,
    'taxa_alfabetizacao deve estar entre 0 e 100.'
FROM municipio

UNION ALL
SELECT
    'GOLD_IND_MUN_FIDELIDADE', 'indicadores_municipio',
    diferencas = 0,
    CAST(diferencas AS STRING), '0', TRUE,
    'Comparação integral Gold versus Silver.'
FROM municipio

UNION ALL
SELECT
    'GOLD_META_BR_CONTAGEM', 'metas_brasil',
    linhas_gold = linhas_silver,
    CAST(linhas_gold AS STRING), CAST(linhas_silver AS STRING), TRUE,
    'Contagem Gold deve ser igual à Silver.'
FROM brasil

UNION ALL
SELECT
    'GOLD_META_BR_UNICIDADE', 'metas_brasil',
    duplicadas = 0,
    CAST(duplicadas AS STRING), '0', TRUE,
    'Chave: ano_publicacao, rede_codigo, ano_meta.'
FROM brasil

UNION ALL
SELECT
    'GOLD_META_BR_NULOS', 'metas_brasil',
    chaves_nulas = 0,
    CAST(chaves_nulas AS STRING), '0', TRUE,
    'Colunas-chave não podem ser nulas.'
FROM brasil

UNION ALL
SELECT
    'GOLD_META_BR_DOMINIO', 'metas_brasil',
    dominio_invalido = 0,
    CAST(dominio_invalido AS STRING), '0', TRUE,
    'valor_meta e taxa_publicada devem estar entre 0 e 100, quando preenchidas.'
FROM brasil

UNION ALL
SELECT
    'GOLD_META_BR_FIDELIDADE', 'metas_brasil',
    diferencas = 0,
    CAST(diferencas AS STRING), '0', TRUE,
    'Comparação integral Gold versus Silver.'
FROM brasil

UNION ALL
SELECT
    'GOLD_META_UF_CONTAGEM', 'metas_uf',
    linhas_gold = linhas_silver,
    CAST(linhas_gold AS STRING), CAST(linhas_silver AS STRING), TRUE,
    'Contagem Gold deve ser igual à Silver.'
FROM metas_uf

UNION ALL
SELECT
    'GOLD_META_UF_UNICIDADE', 'metas_uf',
    duplicadas = 0,
    CAST(duplicadas AS STRING), '0', TRUE,
    'Chave: ano_publicacao, sigla_uf, rede_codigo, ano_meta.'
FROM metas_uf

UNION ALL
SELECT
    'GOLD_META_UF_NULOS', 'metas_uf',
    chaves_nulas = 0,
    CAST(chaves_nulas AS STRING), '0', TRUE,
    'Colunas-chave não podem ser nulas.'
FROM metas_uf

UNION ALL
SELECT
    'GOLD_META_UF_DOMINIO', 'metas_uf',
    dominio_invalido = 0,
    CAST(dominio_invalido AS STRING), '0', TRUE,
    'valor_meta e taxa_publicada devem estar entre 0 e 100, quando preenchidas.'
FROM metas_uf

UNION ALL
SELECT
    'GOLD_META_UF_FIDELIDADE', 'metas_uf',
    diferencas = 0,
    CAST(diferencas AS STRING), '0', TRUE,
    'Comparação integral Gold versus Silver.'
FROM metas_uf

UNION ALL
SELECT
    'GOLD_META_MUN_CONTAGEM', 'metas_municipio',
    linhas_gold = linhas_silver,
    CAST(linhas_gold AS STRING), CAST(linhas_silver AS STRING), TRUE,
    'Contagem Gold deve ser igual à Silver.'
FROM metas_municipio

UNION ALL
SELECT
    'GOLD_META_MUN_UNICIDADE', 'metas_municipio',
    duplicadas = 0,
    CAST(duplicadas AS STRING), '0', TRUE,
    'Chave: ano_publicacao, id_municipio, rede_codigo, ano_meta.'
FROM metas_municipio

UNION ALL
SELECT
    'GOLD_META_MUN_NULOS', 'metas_municipio',
    chaves_nulas = 0,
    CAST(chaves_nulas AS STRING), '0', TRUE,
    'Colunas-chave não podem ser nulas.'
FROM metas_municipio

UNION ALL
SELECT
    'GOLD_META_MUN_DOMINIO', 'metas_municipio',
    dominio_invalido = 0,
    CAST(dominio_invalido AS STRING), '0', TRUE,
    'valor_meta e taxa_publicada devem estar entre 0 e 100, quando preenchidas.'
FROM metas_municipio

UNION ALL
SELECT
    'GOLD_META_MUN_FIDELIDADE', 'metas_municipio',
    diferencas = 0,
    CAST(diferencas AS STRING), '0', TRUE,
    'Comparação integral Gold versus Silver.'
FROM metas_municipio;
