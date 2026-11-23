"""Métricas de execução persistidas em ops.metricas_execucao (acumulam, nunca sobrescrevem)."""
import time
import uuid
from contextlib import contextmanager
from datetime import datetime, timezone

from google.cloud import bigquery

from src.common import config

TABELA = f"{config.PROJECT}.{config.DS_OPS}.metricas_execucao"

SCHEMA = [
    bigquery.SchemaField("run_id", "STRING"),
    bigquery.SchemaField("pipeline", "STRING"),
    bigquery.SchemaField("etapa", "STRING"),
    bigquery.SchemaField("tabela", "STRING"),
    bigquery.SchemaField("status", "STRING"),  # SUCESSO | FALHA | PULADA
    bigquery.SchemaField("inicio", "TIMESTAMP"),
    bigquery.SchemaField("fim", "TIMESTAMP"),
    bigquery.SchemaField("duracao_s", "FLOAT64"),
    bigquery.SchemaField("linhas_entrada", "INT64"),
    bigquery.SchemaField("linhas_saida", "INT64"),
    bigquery.SchemaField("bytes_processados", "INT64"),
    bigquery.SchemaField("bytes_saida", "INT64"),
    bigquery.SchemaField("job_id", "STRING"),
    bigquery.SchemaField("fonte_modificada_em", "TIMESTAMP"),
    bigquery.SchemaField("erro", "STRING"),
]


def agora() -> datetime:
    return datetime.now(timezone.utc)


def novo_run_id() -> str:
    return agora().strftime("%Y%m%dT%H%M%SZ") + "-" + uuid.uuid4().hex[:6]


def garantir_tabela(client: bigquery.Client) -> None:
    client.create_table(bigquery.Table(TABELA, schema=SCHEMA), exists_ok=True)


def registrar(client: bigquery.Client, registro: dict) -> None:
    """Acrescenta uma linha (load job em lote: gratuito e sem streaming buffer)."""
    linha = {k: (v.isoformat() if isinstance(v, datetime) else v) for k, v in registro.items()}
    cfg = bigquery.LoadJobConfig(schema=SCHEMA, write_disposition="WRITE_APPEND")
    client.load_table_from_json([linha], TABELA, job_config=cfg).result()


@contextmanager
def etapa(client, run_id: str, pipeline: str, nome: str, tabela: str | None = None):
    """Mede e persiste uma etapa. Se o corpo falhar, grava FALHA e RELANÇA a exceção."""
    t0 = time.monotonic()
    reg = {"run_id": run_id, "pipeline": pipeline, "etapa": nome, "tabela": tabela,
           "status": "SUCESSO", "inicio": agora()}
    try:
        yield reg
    except Exception as exc:
        reg["status"] = "FALHA"
        reg["erro"] = repr(exc)[:1000]
        raise
    finally:
        reg["fim"] = agora()
        reg["duracao_s"] = round(time.monotonic() - t0, 3)
        registrar(client, reg)
        print(f"[{reg['status']}] {nome} {tabela or ''} | {reg['duracao_s']}s | "
              f"entrada={reg.get('linhas_entrada')} saida={reg.get('linhas_saida')} "
              f"bytes={reg.get('bytes_processados')}")
