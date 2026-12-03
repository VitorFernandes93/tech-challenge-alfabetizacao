"""Publica a Gold somente após aprovação do Quality Gate."""

from google.cloud import bigquery

from src.common import alerts, config, metrics
from src.gold.validate import validar


TABELAS = [
    "indicadores_uf",
    "indicadores_municipio",
    "metas_brasil",
    "metas_uf",
    "metas_municipio",
]


def publicar(client: bigquery.Client, run_id: str) -> None:
    """Copia as tabelas de gold_stg para gold após a validação."""

    # O dataset definitivo só será criado depois da aprovação.
    dataset = bigquery.Dataset(
        f"{config.PROJECT}.{config.DS_GOLD}"
    )
    dataset.location = config.BQ_LOCATION
    client.create_dataset(dataset, exists_ok=True)

    for tabela in TABELAS:
        origem_id = (
            f"{config.PROJECT}.{config.DS_GOLD_STG}.{tabela}"
        )
        destino_id = (
            f"{config.PROJECT}.{config.DS_GOLD}.{tabela}"
        )

        with metrics.etapa(
            client, run_id, "gold", "publish", tabela
        ) as reg:
            origem = client.get_table(origem_id)
            reg["linhas_entrada"] = origem.num_rows

            sql = f"""
                CREATE OR REPLACE TABLE `{destino_id}` AS
                SELECT *
                FROM `{origem_id}`
            """

            job = client.query(sql)
            job.result()

            destino = client.get_table(destino_id)

            reg["job_id"] = job.job_id
            reg["bytes_processados"] = job.total_bytes_processed
            reg["linhas_saida"] = destino.num_rows

            print(
                f"[PUBLICAÇÃO] {tabela}: "
                f"{destino.num_rows:,} linhas"
            )

    print(
        "[SUCESSO] Todas as tabelas foram publicadas em Gold."
    )


def main() -> None:
    client = bigquery.Client(
        project=config.PROJECT,
        location=config.BQ_LOCATION,
    )

    metrics.garantir_tabela(client)

    run_id = metrics.novo_run_id()
    print(f"run_id={run_id}")

    try:
        print("[ETAPA 1] Executando Quality Gate Gold...")
        validar(client, run_id)

        print("[ETAPA 2] Quality Gate Gold aprovado.")
        print("[ETAPA 3] Iniciando publicação...")

        publicar(client, run_id)

    except Exception as exc:
        alerts.enviar_alerta(
            f"Publicação Gold FALHOU (run {run_id})",
            repr(exc),
        )
        raise


if __name__ == "__main__":
    main()
