"""Quality Gate: executa regras, registra auditoria e bloqueia publicação."""

from datetime import datetime, timezone
from pathlib import Path

from google.cloud import bigquery

from src.common import alerts, config, metrics


ROOT = Path(__file__).resolve().parents[2]
SQL_AUDITORIA = ROOT / "sql" / "quality" / "01_resultados_qualidade.sql"
SQL_REGRAS = ROOT / "sql" / "quality" / "11_regras.sql"

TABELA_AUDITORIA = (
    f"{config.PROJECT}.{config.DS_OPS}.resultados_qualidade"
)

SCHEMA_AUDITORIA = [
    bigquery.SchemaField("run_id", "STRING", mode="REQUIRED"),
    bigquery.SchemaField("regra_id", "STRING", mode="REQUIRED"),
    bigquery.SchemaField("tabela", "STRING"),
    bigquery.SchemaField("status", "STRING", mode="REQUIRED"),
    bigquery.SchemaField("valor_obtido", "STRING"),
    bigquery.SchemaField("valor_esperado", "STRING"),
    bigquery.SchemaField("bloqueante", "BOOL", mode="REQUIRED"),
    bigquery.SchemaField("detalhe", "STRING"),
    bigquery.SchemaField("executado_em", "TIMESTAMP", mode="REQUIRED"),
]


def validar(
    client: bigquery.Client,
    run_id: str,
    arquivo_sql: Path = SQL_REGRAS,
) -> None:
    """Executa as regras e bloqueia o processo se houver falha bloqueante."""

    # Garante a existência da tabela de auditoria.
    ddl = SQL_AUDITORIA.read_text()
    client.query(ddl).result()

    if not arquivo_sql.exists():
        raise FileNotFoundError(
            f"Arquivo de regras não encontrado: {arquivo_sql}"
        )

    sql = arquivo_sql.read_text()

    with metrics.etapa(
        client, run_id, "silver", "quality_gate"
    ) as reg:

        job = client.query(sql)
        resultados = list(job.result())

        if not resultados:
            raise RuntimeError(
                "O SQL de qualidade não retornou nenhuma regra."
            )

        agora = datetime.now(timezone.utc).isoformat()
        auditoria = []

        for resultado in resultados:
            aprovada = bool(resultado["aprovada"])
            bloqueante = bool(resultado["bloqueante"])

            auditoria.append({
                "run_id": run_id,
                "regra_id": resultado["regra_id"],
                "tabela": resultado["tabela"],
                "status": "APROVADO" if aprovada else "REPROVADO",
                "valor_obtido": (
                    None if resultado["valor_obtido"] is None
                    else str(resultado["valor_obtido"])
                ),
                "valor_esperado": (
                    None if resultado["valor_esperado"] is None
                    else str(resultado["valor_esperado"])
                ),
                "bloqueante": bloqueante,
                "detalhe": resultado["detalhe"],
                "executado_em": agora,
            })

        # Persiste todas as regras antes de decidir pela publicação.
        load_config = bigquery.LoadJobConfig(
            schema=SCHEMA_AUDITORIA,
            write_disposition="WRITE_APPEND",
        )

        client.load_table_from_json(
            auditoria,
            TABELA_AUDITORIA,
            job_config=load_config,
        ).result()

        falhas_bloqueantes = [
            r for r in auditoria
            if r["bloqueante"] and r["status"] == "REPROVADO"
        ]

        reg["linhas_saida"] = len(auditoria)
        reg["bytes_processados"] = job.total_bytes_processed
        reg["job_id"] = job.job_id

        aprovadas = sum(
            1 for r in auditoria if r["status"] == "APROVADO"
        )

        print(
            f"[QUALITY] {aprovadas}/{len(auditoria)} regras aprovadas"
        )

        if falhas_bloqueantes:
            detalhes = ", ".join(
                r["regra_id"] for r in falhas_bloqueantes
            )
            raise RuntimeError(
                f"Quality Gate reprovado. "
                f"Falhas bloqueantes: {detalhes}"
            )

        print("[QUALITY] Todas as regras bloqueantes foram aprovadas.")


def main() -> None:
    client = bigquery.Client(
        project=config.PROJECT,
        location=config.BQ_LOCATION,
    )

    metrics.garantir_tabela(client)

    run_id = metrics.novo_run_id()
    print(f"run_id={run_id}")

    try:
        validar(client, run_id)
    except Exception as exc:
        alerts.enviar_alerta(
            f"Quality Gate FALHOU (run {run_id})",
            repr(exc),
        )
        raise


if __name__ == "__main__":
    main()
