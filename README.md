# Tech Challenge — Pipeline de Dados de Alfabetização

Pipeline de engenharia de dados desenvolvido como parte do Tech Challenge da FIAP, com foco na ingestão, transformação, qualidade, publicação e monitoramento de dados de avaliação da alfabetização.

O projeto utiliza Google Cloud Platform (GCP), BigQuery e Cloud Storage para estruturar dados em camadas Bronze, Silver e Gold.

## 1. Objetivo

Construir um pipeline batch capaz de:

- Ingerir dados de avaliação da alfabetização.
- Preservar o histórico das cargas.
- Armazenar os dados brutos em uma camada Bronze.
- Transformar e padronizar os dados na camada Silver.
- Construir tabelas analíticas na camada Gold.
- Aplicar regras de qualidade antes da publicação.
- Registrar métricas, auditorias e falhas de execução.
- Exportar os dados brutos em formato Parquet no Google Cloud Storage.

## 2. Arquitetura

O pipeline está organizado em três camadas de dados e uma camada operacional.

### Bronze — dados brutos

Recebe os dados diretamente das tabelas de origem do BigQuery.

Características:

- Ingestão batch.
- Cargas incrementais, verificando a data de modificação da fonte.
- Opção de forçar uma nova carga.
- Histórico preservado por meio de operações append-only.
- Metadados de ingestão: `_run_id`, `_ingested_at` e `_source_table`.
- Exportação para Parquet com compressão Snappy no Cloud Storage.

### Silver — dados tratados

Consome os dados da camada Bronze e aplica transformações SQL.

Principais tabelas:

- `dim_uf`
- `dim_rede`
- `dim_rede_rotulo_meta`
- `resultado_municipio`
- `resultado_uf`
- `meta_brasil`
- `meta_uf`
- `meta_municipio`
- `alunos`

As transformações são construídas primeiro em `silver_stg`. A publicação em `silver` ocorre somente após a aprovação do Quality Gate.

### Gold — dados analíticos

Consome exclusivamente a camada Silver.

Tabelas produzidas:

- `indicadores_uf`
- `indicadores_municipio`
- `metas_brasil`
- `metas_uf`
- `metas_municipio`

A separação entre indicadores e metas preserva as diferentes versões de publicação das metas e evita multiplicações indevidas de registros em cruzamentos analíticos.

As tabelas são construídas em `gold_stg` e publicadas em `gold` somente após a aprovação do Quality Gate Gold.

### Ops — monitoramento e auditoria

A camada operacional registra:

- Métricas de execução em `ops.metricas_execucao`.
- Resultados das regras de qualidade em `ops.resultados_qualidade`.
- Identificadores das execuções.
- Duração, linhas processadas, bytes processados e identificadores dos jobs.
- Status de sucesso, falha ou etapa pulada.

## 3. Tecnologias

- Python
- Google Cloud Platform
- Google BigQuery
- Google Cloud Storage
- SQL
- Parquet e Snappy
- Git e GitHub
- Webhook Discord para alertas de falha

## 4. Estrutura do projeto

```text
tech-challenge-alfabetizacao/
├── config/
├── data_quality/
├── docs/
├── evidencias/
├── reference/
├── sql/
│   ├── gold/
│   ├── quality/
│   └── silver/
├── src/
│   ├── bronze/
│   ├── common/
│   ├── gold/
│   ├── quality/
│   └── silver/
├── tests/
├── .env.example
├── .gitignore
├── README.md
└── requirements.txt
```

## 5. Pré-requisitos

- Python 3.12 ou compatível com as dependências do projeto.
- Projeto configurado no Google Cloud.
- APIs do BigQuery e Cloud Storage habilitadas.
- Bucket do Cloud Storage disponível.
- Acesso às tabelas de origem no BigQuery.
- Credenciais Google Cloud com permissões de leitura e gravação nos recursos utilizados.

## 6. Configuração do ambiente

Clone o repositório:

```bash
git clone https://github.com/VitorFernandes93/tech-challenge-alfabetizacao.git
cd tech-challenge-alfabetizacao
```

Crie e ative o ambiente virtual:

```bash
python -m venv .venv
source .venv/bin/activate
```

Instale as dependências do projeto:

```bash
pip install -r requirements.txt
```

Configure as variáveis de ambiente:

```bash
cp .env.example .env
```

Edite o arquivo `.env` com os dados do seu projeto Google Cloud:

```env
GCP_PROJECT=seu-projeto-gcp
BQ_LOCATION=US
GCS_BUCKET=seu-bucket-gcs
SOURCE_DATASET=basedosdados.br_inep_avaliacao_alfabetizacao
ALERT_WEBHOOK_URL=
```

O `ALERT_WEBHOOK_URL` é opcional e pode ser preenchido com o webhook do Discord para receber alertas de execução.

## 7. Autenticação no Google Cloud

No Cloud Shell, a autenticação do Google Cloud normalmente já está disponível para o usuário conectado.

Configure o projeto que será utilizado pelo gcloud:

```bash
gcloud config set project SEU_PROJETO_GCP
```

Se a aplicação solicitar credenciais de Application Default Credentials (ADC), execute:

```bash
gcloud auth application-default login
```

Substitua `SEU_PROJETO_GCP` pelo ID do seu projeto Google Cloud.

## 8. Execução do pipeline

Execute as etapas na ordem apresentada, a partir da raiz do repositório e com o ambiente virtual ativado.

### 8.1. Ingestão da camada Bronze

```bash
python -m src.bronze.ingest
```

Para forçar uma nova ingestão:

```bash
python -m src.bronze.ingest --forcar
```

### 8.2. Construção e publicação da camada Silver

```bash
python -m src.silver.build_staging
python -m src.silver.publish
```

A publicação da Silver é precedida pela validação de qualidade implementada no fluxo de publicação.

### 8.3. Construção e publicação da camada Gold

```bash
python -m src.gold.build_staging
python -m src.gold.publish
```

A publicação da Gold executa o Quality Gate da camada antes de disponibilizar as tabelas finais no dataset `gold`.

Consulte os logs do terminal e as tabelas de métricas e auditoria no BigQuery para acompanhar o resultado de cada execução.

## 9. Quality Gate e validações

O projeto utiliza Quality Gates para verificar a qualidade dos dados antes da publicação das camadas analíticas.

### 9.1. Camada Silver

O Quality Gate da Silver executa 49 regras de validação, sendo 40 bloqueantes e 9 informativas. As regras verificam aspectos como:

- Domínio dos códigos categóricos utilizados nos microdados.
- Valores válidos para pesos e taxas.
- Unicidade das chaves de negócio.
- Preenchimento de campos essenciais.
- Integridade dos relacionamentos entre tabelas e dimensões.
- Consistência entre os códigos de município e suas respectivas UFs.

Os resultados das regras são registrados na tabela de auditoria `ops.resultados_qualidade`. Uma falha em regra bloqueante impede a continuidade da publicação.

### 9.2. Camada Gold

O Quality Gate da Gold executa 25 regras bloqueantes, distribuídas entre as cinco tabelas finais. As verificações incluem:

- Contagem de registros.
- Unicidade das chaves definidas para cada tabela.
- Ausência de nulos em campos essenciais.
- Validação dos domínios de taxas e metas.
- Fidelidade dos dados publicados em relação às tabelas de origem da Silver.

A publicação da Gold somente ocorre quando todas as regras são aprovadas.

### 9.3. Auditoria e tratamento de falhas

As execuções registram os resultados das validações e o status das etapas nas tabelas operacionais do BigQuery. Quando uma validação bloqueante falha, o fluxo interrompe a publicação e propaga o erro.


## 10. Monitoramento, métricas e alertas

O pipeline registra informações operacionais das etapas executadas na tabela `ops.metricas_execucao`, no BigQuery.

Cada execução recebe um identificador `run_id`, utilizado para relacionar os registros produzidos durante o processamento. As métricas incluem informações como:

- Nome da etapa e do pipeline.
- Status da execução.
- Duração da etapa.
- Quantidade de registros de entrada e saída, quando aplicável.
- Bytes processados pelo BigQuery.
- Identificador do job executado.
- Detalhes de erro, quando ocorrer uma falha.

Esses registros permitem acompanhar as execuções, identificar falhas e analisar o processamento realizado em cada etapa.

### 10.1. Alertas

O projeto possui integração opcional com webhook do Discord. Para habilitar o envio de alertas, configure a variável `ALERT_WEBHOOK_URL` no arquivo `.env`.

Quando configurado, o mecanismo de alertas pode notificar falhas capturadas pelos fluxos de execução. Sem um webhook configurado, o alerta não é enviado ao Discord.


## 11. Arquitetura e decisões de modelagem

### 11.1. Organização em camadas

O pipeline organiza os dados em camadas com responsabilidades distintas:

- **Bronze:** recebe e armazena os dados de origem, preservando a camada de ingestão.
- **Silver:** disponibiliza dados tratados e estruturados, com dimensões, resultados e metas preparados para análise.
- **Gold:** contém as tabelas analíticas finais, organizadas para consumo.
- **Ops:** concentra informações operacionais, métricas de execução e resultados das validações de qualidade.

As camadas de staging `silver_stg` e `gold_stg` são utilizadas durante a construção e validação dos dados antes da publicação nas respectivas camadas finais.

### 11.2. Separação entre indicadores e metas

Na Gold, resultados observados e metas foram mantidos em tabelas separadas. Essa decisão evita multiplicação de registros (*fanout*) ao relacionar resultados com diferentes versões de publicação das metas.

As tabelas finais são:

**Indicadores:**
- `gold.indicadores_uf`
- `gold.indicadores_municipio`

**Metas:**
- `gold.metas_brasil`
- `gold.metas_uf`
- `gold.metas_municipio`

### 11.3. Preservação das versões das metas

As tabelas de metas preservam `ano_publicacao` e `ano_meta`:

- `ano_publicacao` identifica a versão/publicação da meta.
- `ano_meta` identifica o ano ao qual a meta se refere.

As diferentes publicações são mantidas, sem escolher automaticamente uma versão como definitiva.

### 11.4. Critérios de comparação e tratamento de ausências

Para as comparações entre resultados e metas, foram considerados os mapeamentos de rede documentados na dimensão `silver.dim_rede_rotulo_meta`:

- Meta municipal: rede `3`.
- Meta estadual: rede `5`.
- Meta Brasil: rede `5`.

Valores ausentes permanecem como `NULL`; não são convertidos automaticamente em zero. A ausência de resultado para determinada localidade ou período não é interpretada como resultado igual a zero.

Os resultados publicados nas tabelas Silver são utilizados como fonte dos indicadores. Os microdados podem apoiar análises complementares, mas as taxas reconstruídas a partir deles não substituem automaticamente os indicadores publicados.

### 11.5. Organização física das tabelas Gold

As tabelas Gold utilizam particionamento por ano ou ano da meta, conforme a natureza da tabela, e agrupamento (*clustering*) por colunas de localização, rede e/ou publicação. Essa organização busca facilitar consultas analíticas por período e dimensão.


## 12. Resultados da execução

Na execução de referência da camada Gold, as cinco tabelas foram construídas em staging, validadas e publicadas no dataset `gold`.

| Tabela | Registros publicados |
|---|---:|
| `indicadores_uf` | 145 |
| `indicadores_municipio` | 23.995 |
| `metas_brasil` | 21 |
| `metas_uf` | 567 |
| `metas_municipio` | 74.928 |
| **Total** | **99.656** |

O Quality Gate da Gold aprovou as 25 regras de validação antes da publicação. As contagens das tabelas publicadas corresponderam às respectivas tabelas de staging.

As métricas da execução foram registradas em `ops.metricas_execucao`, incluindo o status das etapas, duração, quantidade de registros e informações dos jobs do BigQuery.

### 12.1. Cobertura e interpretação dos dados

A cobertura dos dados varia conforme o ano, a localidade, a rede de ensino e a publicação da meta. Portanto, a ausência de um registro não deve ser interpretada como valor zero.

As metas possuem diferentes versões identificadas por `ano_publicacao`. Para análises comparativas, é necessário selecionar explicitamente a publicação desejada e o respectivo `ano_meta`.

Os resultados estaduais não cobrem necessariamente todas as UFs em todos os anos e redes. Da mesma forma, não foi criado um indicador nacional de resultado a partir de média simples das UFs.


## 13. Limitações e melhorias futuras

Alguns pontos permanecem como oportunidades de evolução do projeto:

- **Publicação não transacional:** a publicação das tabelas é realizada individualmente. Uma falha durante o processo pode deixar tabelas em versões diferentes. Uma evolução possível é implementar versionamento e estratégia de rollback.
- **Alertas:** a integração com webhook do Discord está implementada, mas o fluxo completo de notificação ainda precisa de um teste controlado de ponta a ponta.
- **Cobertura dos dados:** resultados e metas apresentam diferenças de cobertura por ano, localidade e rede. As análises devem considerar essas limitações e preservar valores ausentes como `NULL`.
- **Indicador nacional:** não foi criado um indicador Brasil de resultado a partir de média simples das UFs, pois esse método não foi validado como representativo do indicador oficial.
- **Reconstrução pelos microdados:** as taxas calculadas diretamente dos microdados não reproduziram integralmente todos os indicadores publicados. Por isso, os resultados oficiais disponibilizados na Silver permanecem como fonte dos indicadores da Gold.

Esses pontos podem orientar melhorias de confiabilidade operacional, monitoramento e ampliação das análises.
