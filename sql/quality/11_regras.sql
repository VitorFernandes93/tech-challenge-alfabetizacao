-- Quality Gate da Silver Staging
-- Uma linha por regra, com resultado pronto para auditoria.

WITH
-- =========================================================
-- 1. DOMÍNIO: códigos e intervalos permitidos
-- =========================================================
dominio AS (
  SELECT
    'alunos' AS tabela,
    'alfabetizado_cod' AS verificacao,
    COUNTIF(alfabetizado_cod IS NOT NULL
      AND alfabetizado_cod NOT IN ('0', '1')) AS erros,
    COUNT(*) AS total
  FROM `prismatic-fact-512912-r5.silver_stg.alunos`

  UNION ALL
  SELECT 'alunos', 'presenca_cod',
    COUNTIF(presenca_cod IS NOT NULL
      AND presenca_cod NOT IN ('0', '1')), COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.alunos`

  UNION ALL
  SELECT 'alunos', 'caderno_cod',
    COUNTIF(caderno_cod IS NOT NULL
      AND caderno_cod NOT IN ('0', '1')), COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.alunos`

  UNION ALL
  SELECT 'alunos', 'peso_aluno_negativo',
    COUNTIF(peso_aluno < 0), COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.alunos`

  UNION ALL
  SELECT 'resultado_municipio', 'taxa_fora_0_100',
    COUNTIF(taxa_alfabetizacao < 0 OR taxa_alfabetizacao > 100),
    COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio`

  UNION ALL
  SELECT 'resultado_uf', 'taxa_fora_0_100',
    COUNTIF(taxa_alfabetizacao < 0 OR taxa_alfabetizacao > 100),
    COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_uf`

  UNION ALL
  SELECT 'meta_municipio', 'valor_meta_fora_0_100',
    COUNTIF(valor_meta < 0 OR valor_meta > 100), COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio`

  UNION ALL
  SELECT 'meta_uf', 'valor_meta_fora_0_100',
    COUNTIF(valor_meta < 0 OR valor_meta > 100), COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_uf`

  UNION ALL
  SELECT 'meta_brasil', 'valor_meta_fora_0_100',
    COUNTIF(valor_meta < 0 OR valor_meta > 100), COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_brasil`
),

-- =========================================================
-- 2. NULOS EM COLUNAS ESSENCIAIS
-- =========================================================
nulos AS (
  SELECT 'alunos' AS tabela, 'id_aluno' AS coluna,
    COUNTIF(id_aluno IS NULL) AS erros, COUNT(*) AS total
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
),

-- =========================================================
-- 3. UNICIDADE DAS CHAVES CANDIDATAS
-- =========================================================
chaves AS (
  SELECT
    'alunos' AS tabela,
    'ano + id_aluno' AS chave,
    COUNT(*) AS total,
    COUNT(DISTINCT TO_JSON_STRING(STRUCT(ano, id_aluno))) AS distintas
  FROM `prismatic-fact-512912-r5.silver_stg.alunos`

  UNION ALL
  SELECT 'resultado_municipio',
    'ano + id_municipio + serie + rede_codigo',
    COUNT(*),
    COUNT(DISTINCT TO_JSON_STRING(
      STRUCT(ano, id_municipio, serie, rede_codigo)))
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio`

  UNION ALL
  SELECT 'resultado_uf',
    'ano + sigla_uf + serie + rede_codigo',
    COUNT(*),
    COUNT(DISTINCT TO_JSON_STRING(
      STRUCT(ano, sigla_uf, serie, rede_codigo)))
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_uf`

  UNION ALL
  SELECT 'meta_municipio',
    'ano_publicacao + id_municipio + rede_codigo + ano_meta',
    COUNT(*),
    COUNT(DISTINCT TO_JSON_STRING(
      STRUCT(ano_publicacao, id_municipio, rede_codigo, ano_meta)))
  FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio`

  UNION ALL
  SELECT 'meta_uf',
    'ano_publicacao + sigla_uf + rede_codigo + ano_meta',
    COUNT(*),
    COUNT(DISTINCT TO_JSON_STRING(
      STRUCT(ano_publicacao, sigla_uf, rede_codigo, ano_meta)))
  FROM `prismatic-fact-512912-r5.silver_stg.meta_uf`

  UNION ALL
  SELECT 'meta_brasil',
    'ano_publicacao + rede_codigo + ano_meta',
    COUNT(*),
    COUNT(DISTINCT TO_JSON_STRING(
      STRUCT(ano_publicacao, rede_codigo, ano_meta)))
  FROM `prismatic-fact-512912-r5.silver_stg.meta_brasil`
),

-- =========================================================
-- 4. UNICIDADE DAS DIMENSÕES
-- =========================================================
dimensoes AS (
  SELECT 'dim_uf' AS tabela,
    COUNT(*) AS total,
    COUNT(DISTINCT sigla_uf) AS distintas
  FROM `prismatic-fact-512912-r5.silver_stg.dim_uf`

  UNION ALL
  SELECT 'dim_rede', COUNT(*),
    COUNT(DISTINCT rede_codigo)
  FROM `prismatic-fact-512912-r5.silver_stg.dim_rede`

  UNION ALL
  SELECT 'dim_rede_rotulo_meta', COUNT(*),
    COUNT(DISTINCT TO_JSON_STRING(STRUCT(rotulo, rede_codigo)))
  FROM `prismatic-fact-512912-r5.silver_stg.dim_rede_rotulo_meta`
),

-- =========================================================
-- 5. CORRESPONDÊNCIA DOS RELACIONAMENTOS
-- =========================================================
relacionamentos AS (
  SELECT 'alunos -> dim_uf' AS relacionamento,
    COUNT(*) AS total,
    COUNTIF(uf.sigla_uf IS NOT NULL) AS correspondencias
  FROM `prismatic-fact-512912-r5.silver_stg.alunos` a
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` uf
    ON a.sigla_uf = uf.sigla_uf

  UNION ALL
  SELECT 'alunos -> dim_rede', COUNT(*),
    COUNTIF(rede.rede_codigo IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.alunos` a
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede` rede
    ON a.rede_codigo = rede.rede_codigo

  UNION ALL
  SELECT 'resultado_municipio -> dim_uf', COUNT(*),
    COUNTIF(uf.sigla_uf IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio` origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` uf
    ON origem.sigla_uf = uf.sigla_uf

  UNION ALL
  SELECT 'resultado_municipio -> dim_rede', COUNT(*),
    COUNTIF(rede.rede_codigo IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio` origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede` rede
    ON origem.rede_codigo = rede.rede_codigo

  UNION ALL
  SELECT 'resultado_uf -> dim_uf', COUNT(*),
    COUNTIF(uf.sigla_uf IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_uf` origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` uf
    ON origem.sigla_uf = uf.sigla_uf

  UNION ALL
  SELECT 'resultado_uf -> dim_rede', COUNT(*),
    COUNTIF(rede.rede_codigo IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_uf` origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede` rede
    ON origem.rede_codigo = rede.rede_codigo

  UNION ALL
  SELECT 'meta_brasil -> dim_rede_rotulo_meta', COUNT(*),
    COUNTIF(dim.rotulo IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_brasil` origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede_rotulo_meta` dim
    ON origem.rede_rotulo = dim.rotulo
   AND origem.rede_codigo = dim.rede_codigo

  UNION ALL
  SELECT 'meta_uf -> dim_rede_rotulo_meta', COUNT(*),
    COUNTIF(dim.rotulo IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_uf` origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede_rotulo_meta` dim
    ON origem.rede_rotulo = dim.rotulo
   AND origem.rede_codigo = dim.rede_codigo

  UNION ALL
  SELECT 'meta_uf -> dim_uf', COUNT(*),
    COUNTIF(uf.sigla_uf IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_uf` origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` uf
    ON origem.sigla_uf = uf.sigla_uf

  UNION ALL
  SELECT 'meta_municipio -> dim_rede_rotulo_meta', COUNT(*),
    COUNTIF(dim.rotulo IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio` origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_rede_rotulo_meta` dim
    ON origem.rede_rotulo = dim.rotulo
   AND origem.rede_codigo = dim.rede_codigo

  UNION ALL
  SELECT 'meta_municipio -> dim_uf', COUNT(*),
    COUNTIF(uf.sigla_uf IS NOT NULL)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio` origem
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` uf
    ON origem.sigla_uf = uf.sigla_uf
),

-- =========================================================
-- 6. CONSISTÊNCIA GEOGRÁFICA MUNICÍPIO x UF
-- =========================================================
registros_geograficos AS (
  SELECT 'alunos' AS tabela, id_municipio, sigla_uf
  FROM `prismatic-fact-512912-r5.silver_stg.alunos`

  UNION ALL
  SELECT 'meta_municipio', id_municipio, sigla_uf
  FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio`

  UNION ALL
  SELECT 'resultado_municipio', id_municipio, sigla_uf
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio`
),

geografia AS (
  SELECT
    r.tabela,
    COUNT(*) AS total,
    COUNTIF(
      uf.cod_uf IS NOT NULL
      AND SAFE_CAST(SUBSTR(r.id_municipio, 1, 2) AS INT64) = uf.cod_uf
    ) AS consistentes
  FROM registros_geograficos r
  LEFT JOIN `prismatic-fact-512912-r5.silver_stg.dim_uf` uf
    ON r.sigla_uf = uf.sigla_uf
  GROUP BY r.tabela
),

-- =========================================================
-- 7. VOLUME DAS NOVE TABELAS (INFORMATIVO)
-- =========================================================
volumes AS (
  SELECT 'alunos' AS tabela, COUNT(*) AS total
  FROM `prismatic-fact-512912-r5.silver_stg.alunos`

  UNION ALL
  SELECT 'dim_uf', COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.dim_uf`

  UNION ALL
  SELECT 'dim_rede', COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.dim_rede`

  UNION ALL
  SELECT 'dim_rede_rotulo_meta', COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.dim_rede_rotulo_meta`

  UNION ALL
  SELECT 'resultado_municipio', COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_municipio`

  UNION ALL
  SELECT 'resultado_uf', COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.resultado_uf`

  UNION ALL
  SELECT 'meta_brasil', COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_brasil`

  UNION ALL
  SELECT 'meta_uf', COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_uf`

  UNION ALL
  SELECT 'meta_municipio', COUNT(*)
  FROM `prismatic-fact-512912-r5.silver_stg.meta_municipio`
)

-- =========================================================
-- RESULTADO PADRONIZADO PARA O EXECUTOR PYTHON
-- =========================================================

-- Domínio
SELECT
  CONCAT('DOM_', tabela, '_', verificacao) AS regra_id,
  tabela,
  CAST(erros AS STRING) AS valor_obtido,
  '0' AS valor_esperado,
  TRUE AS bloqueante,
  erros = 0 AS aprovada,
  CONCAT(verificacao, ': ', CAST(erros AS STRING),
         ' ocorrência(s) inválida(s) em ',
         CAST(total AS STRING), ' registro(s).') AS detalhe
FROM dominio

UNION ALL

-- Nulos essenciais
SELECT
  CONCAT('NULO_', tabela, '_', coluna),
  tabela,
  CAST(erros AS STRING),
  '0',
  TRUE,
  erros = 0,
  CONCAT('Nulos em ', coluna, ': ', CAST(erros AS STRING),
         ' de ', CAST(total AS STRING), ' registros.')
FROM nulos

UNION ALL

-- Unicidade das chaves candidatas
SELECT
  CONCAT('DUP_', tabela),
  tabela,
  CAST(total - distintas AS STRING),
  '0',
  TRUE,
  total = distintas,
  CONCAT('Chave candidata: ', chave,
         '. Registros excedentes: ',
         CAST(total - distintas AS STRING), '.')
FROM chaves

UNION ALL

-- Unicidade das dimensões
SELECT
  CONCAT('DIM_DUP_', tabela),
  tabela,
  CAST(total - distintas AS STRING),
  '0',
  TRUE,
  total = distintas,
  CONCAT('Registros excedentes na chave da dimensão: ',
         CAST(total - distintas AS STRING), '.')
FROM dimensoes

UNION ALL

-- Taxa de correspondência: limiar mínimo de 100%
SELECT
  CONCAT('JOIN_', REPLACE(relacionamento, ' ', '_')),
  relacionamento,
  CONCAT(CAST(ROUND(
    100 * SAFE_DIVIDE(correspondencias, total), 4
  ) AS STRING), '%'),
  '100%',
  TRUE,
  total > 0 AND correspondencias = total,
  CONCAT(
    CAST(correspondencias AS STRING), ' correspondências de ',
    CAST(total AS STRING), ' registros; ',
    CAST(total - correspondencias AS STRING),
    ' sem correspondência.'
  )
FROM relacionamentos

UNION ALL

-- Consistência geográfica
SELECT
  CONCAT('GEO_', tabela),
  tabela,
  CAST(total - consistentes AS STRING),
  '0',
  TRUE,
  total = consistentes,
  CONCAT(
    CAST(consistentes AS STRING), ' registros consistentes de ',
    CAST(total AS STRING), '; ',
    CAST(total - consistentes AS STRING),
    ' inconsistência(s) município-UF.'
  )
FROM geografia

UNION ALL

-- Volume informativo: não bloqueia a execução
SELECT
  CONCAT('VOL_', tabela),
  tabela,
  CAST(total AS STRING),
  'Registrar volume; sem limiar mínimo nesta versão',
  FALSE,
  TRUE,
  CONCAT('Volume observado: ', CAST(total AS STRING), ' registros.')
FROM volumes

ORDER BY regra_id;
