"""Quality Gate da camada Gold: valida staging antes da publicação."""

from datetime import datetime, timezone
from pathlib import Path

from google.cloud import bigquery

from src.common import alerts, config, metrics


ROOT = Path(__file__).resolve().parents[2]
SQL_REGRAS = ROOT / "sql" / "gold" / "11_regras.sql"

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


def validar(client: bigquery.Client, run_id: str) -> None:
    """Executa as regras Gold, persiste auditoria e bloqueia em caso de falha."""

    if not SQL_REGRAS.exists():
        raise FileNotFoundError(
            f"Arquivo de regras não encontrado: {SQL_REGRAS}"
        )

    sql = SQL_REGRAS.read_text().replace(
        "prismatic-fact-512912-r5",
        config.PROJECT,
    )

    with metrics.etapa(
        client, run_id, "gold", "quality_gate"
    ) as reg:

        job = client.query(sql)
        resultados = list(job.result())

        if not resultados:
            raise RuntimeError(
                "O SQL de qualidade Gold não retornou nenhuma regra."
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

        load_config = bigquery.LoadJobConfig(
            schema=SCHEMA_AUDITORIA,
            write_disposition="WRITE_APPEND",
        )

        client.load_table_from_json(
            auditoria,
            TABELA_AUDITORIA,
            job_config=load_config,
        ).result()

        falhas = [
            regra for regra in auditoria
            if regra["bloqueante"] and regra["status"] == "REPROVADO"
        ]

        aprovadas = sum(
            1 for regra in auditoria
            if regra["status"] == "APROVADO"
        )

        reg["linhas_saida"] = len(auditoria)
        reg["bytes_processados"] = job.total_bytes_processed
        reg["job_id"] = job.job_id

        print(
            f"[QUALITY GOLD] {aprovadas}/{len(auditoria)} "
            f"regras aprovadas."
        )

        if falhas:
            detalhes = ", ".join(
                regra["regra_id"] for regra in falhas
            )
            raise RuntimeError(
                f"Quality Gate Gold reprovado. Falhas: {detalhes}"
            )

        print("[QUALITY GOLD] Todas as regras foram aprovadas.")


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
            f"Quality Gate Gold FALHOU (run {run_id})",
            repr(exc),
        )
        raise


if __name__ == "__main__":
    main()
