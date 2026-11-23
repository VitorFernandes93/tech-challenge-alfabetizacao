"""Ingestão batch -> Bronze (append-only: cada execução acrescenta, nada é apagado).

Uso:
    python -m src.bronze.ingest            # só carrega tabelas cuja fonte mudou
    python -m src.bronze.ingest --forcar   # nova carga mesmo sem mudança (acumula)
"""
import argparse

from google.cloud import bigquery, storage

from src.common import alerts, config, metrics

TABELAS = [
    "alunos", "municipio", "uf", "dicionario",
    "meta_alfabetizacao_brasil", "meta_alfabetizacao_uf", "meta_alfabetizacao_municipio",
]


def _params(**kwargs) -> bigquery.QueryJobConfig:
    return bigquery.QueryJobConfig(query_parameters=[
        bigquery.ScalarQueryParameter(k, "TIMESTAMP" if k == "ingested_at" else "STRING", v)
        for k, v in kwargs.items()
    ])


def estado_fonte(client, tabela):
    """Linhas e data da última modificação da tabela de origem (metadados, custo ~0)."""
    sql = (f"SELECT row_count, TIMESTAMP_MILLIS(last_modified_time) AS modificada "
           f"FROM `{config.SOURCE_DATASET}.__TABLES__` WHERE table_id = @t")
    linhas = list(client.query(sql, job_config=_params(t=tabela)).result())
    if not linhas:
        raise RuntimeError(f"Tabela de origem não encontrada: {config.SOURCE_DATASET}.{tabela}")
    return linhas[0].row_count, linhas[0].modificada


def ultima_modificacao_carregada(client, tabela):
    sql = (f"SELECT MAX(fonte_modificada_em) AS m FROM `{metrics.TABELA}` "
           f"WHERE pipeline='bronze' AND etapa='carga_bronze' AND tabela=@t AND status='SUCESSO'")
    return list(client.query(sql, job_config=_params(t=tabela)).result())[0].m


def garantir_tabela_bronze(client, tabela, destino):
    """Cria a tabela (vazia) particionada pela data de ingestão, se ainda não existir."""
    client.query(
        f"CREATE TABLE IF NOT EXISTS `{destino}` PARTITION BY DATE(_ingested_at) AS "
        f"SELECT s.*, CAST(NULL AS STRING) AS _run_id, CAST(NULL AS TIMESTAMP) AS _ingested_at, "
        f"CAST(NULL AS STRING) AS _source_table FROM `{config.SOURCE_DATASET}.{tabela}` s WHERE FALSE"
    ).result()


def tamanho_no_gcs(prefixo: str) -> int:
    gcs = storage.Client(project=config.PROJECT)
    return sum(b.size for b in gcs.list_blobs(config.BUCKET, prefix=prefixo))


def carregar_tabela(client, tabela, run_id, ingested_at, forcar):
    origem = f"{config.SOURCE_DATASET}.{tabela}"
    destino = f"{config.PROJECT}.{config.DS_BRONZE}.{tabela}"
    data = ingested_at.strftime("%Y-%m-%d")
    prefixo = f"bronze/{tabela}/ingestion_date={data}/run_id={run_id}/"

    with metrics.etapa(client, run_id, "bronze", "carga_bronze", tabela) as reg:
        linhas_fonte, modificada = estado_fonte(client, tabela)
        reg["linhas_entrada"] = linhas_fonte
        reg["fonte_modificada_em"] = modificada

        if not forcar and modificada == ultima_modificacao_carregada(client, tabela):
            reg["status"] = "PULADA"  # fonte não mudou desde a última carga com sucesso
            return

        garantir_tabela_bronze(client, tabela, destino)

        # 1) APPEND na Bronze (INSERT nunca apaga o que já existe)
        insert = client.query(
            f"INSERT INTO `{destino}` SELECT s.*, @run_id, @ingested_at, @fonte FROM `{origem}` s",
            job_config=bigquery.QueryJobConfig(query_parameters=[
                bigquery.ScalarQueryParameter("run_id", "STRING", run_id),
                bigquery.ScalarQueryParameter("ingested_at", "TIMESTAMP", ingested_at),
                bigquery.ScalarQueryParameter("fonte", "STRING", origem),
            ]))
        insert.result()
        reg["linhas_saida"] = insert.num_dml_affected_rows
        reg["job_id"] = insert.job_id

        # Regra BLOQUEANTE: o que entrou na Bronze tem que bater com a fonte.
        if reg["linhas_saida"] != linhas_fonte:
            raise RuntimeError(f"{tabela}: Bronze recebeu {reg['linhas_saida']} linhas, fonte tem {linhas_fonte}")

        # 2) Cópia em Parquet/Snappy no data lake (caminho único por execução: histórico preservado).
        #    Lê a FONTE com as mesmas colunas de controle, e não a Bronze: filtrar a Bronze por
        #    _run_id não evita ler a partição do dia inteira, e o custo crescia a cada execução.
        export = client.query(
            f"EXPORT DATA OPTIONS (uri='gs://{config.BUCKET}/{prefixo}part-*.parquet', "
            f"format='PARQUET', compression='SNAPPY') AS "
            f"SELECT s.*, '{run_id}' AS _run_id, TIMESTAMP '{ingested_at.isoformat()}' AS _ingested_at, "
            f"'{origem}' AS _source_table FROM `{origem}` s")
        export.result()

        reg["bytes_processados"] = (insert.total_bytes_processed or 0) + (export.total_bytes_processed or 0)
        reg["bytes_saida"] = tamanho_no_gcs(prefixo)


def main(forcar: bool = False) -> None:
    client = bigquery.Client(project=config.PROJECT, location=config.BQ_LOCATION)
    metrics.garantir_tabela(client)
    run_id = metrics.novo_run_id()
    ingested_at = metrics.agora()
    print(f"run_id={run_id}")
    try:
        for tabela in TABELAS:
            carregar_tabela(client, tabela, run_id, ingested_at, forcar)
    except Exception as exc:
        alerts.enviar_alerta(f"Pipeline Bronze FALHOU (run {run_id})", repr(exc))
        raise  # o processo termina com erro: nada de falha "engolida"


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--forcar", action="store_true", help="carrega mesmo sem mudança na fonte")
    main(forcar=ap.parse_args().forcar)
