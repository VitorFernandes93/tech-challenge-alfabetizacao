-- As tabelas de meta escrevem a rede por TEXTO; as demais, por CÓDIGO. Este mapa liga os dois.
-- Qualquer rótulo fora deste mapa vira 'desconhecido' e reprova a regra de qualidade.
CREATE OR REPLACE TABLE `{project}.silver_stg.dim_rede_rotulo_meta` AS
SELECT * FROM UNNEST([
  STRUCT('Municipal' AS rotulo, '3' AS rede_codigo, 'rótulo igual à descrição do dicionário' AS origem_mapeamento),
  ('Pública', '5', 'inferido e validado: taxa de meta_uf igual à de uf (rede 5) em 100% dos pares de 2023 e 2024')
]);
