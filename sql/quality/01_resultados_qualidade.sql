CREATE TABLE IF NOT EXISTS
  `prismatic-fact-512912-r5.ops.resultados_qualidade`
(
  run_id STRING NOT NULL,
  regra_id STRING NOT NULL,
  tabela STRING,
  status STRING NOT NULL,
  valor_obtido STRING,
  valor_esperado STRING,
  bloqueante BOOL NOT NULL,
  detalhe STRING,
  executado_em TIMESTAMP NOT NULL
)
PARTITION BY DATE(executado_em)
CLUSTER BY run_id, regra_id;
