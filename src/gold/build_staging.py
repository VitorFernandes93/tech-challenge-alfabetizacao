"""Gold (parte 1): constrói tabelas analíticas no dataset gold_stg.

Lê exclusivamente da camada Silver. Não publica tabelas no dataset gold.

Uso: python -m src.gold.build_staging
"""

from pathlib import Path

from google.cloud import bigquery

from src.common import alerts, config, metrics


SQL_DIR = Path(__file__).resolve().parents[2] / "sql" / "gold"

# Tabela Gold -> tabela de origem na Silver.
ORIGEM = {
    "indicadores_uf": "resultado_uf",
    "indicadores_municipio": "resultado_municipio",
    "metas_brasil": "meta_brasil",
    "metas_uf": "meta_uf",
    "metas_municipio": "meta_municipio",
}


def main() -> None:
    client = bigquery.Client(
        project=config.PROJECT,
        location=config.BQ_LOCATION,
    )

    metrics.garantir_tabela(client)

    run_id = metrics.novo_run_id()
    print(f"run_id={run_id}")

    try:
        # Cria o dataset intermediário, caso ainda não exista.
        dataset = bigquery.Dataset(
            f"{config.PROJECT}.{config.DS_GOLD_STG}"
        )
        dataset.location = config.BQ_LOCATION
        client.create_dataset(dataset, exists_ok=True)

        tabelas_esperadas = [
            "indicadores_uf",
            "indicadores_municipio",
            "metas_brasil",
            "metas_uf",
            "metas_municipio",
        ]

        arquivos = [
            SQL_DIR / f"{i:02d}_{tabela}.sql"
            for i, tabela in enumerate(tabelas_esperadas, start=1)
        ]

        ausentes = [str(arquivo) for arquivo in arquivos if not arquivo.is_file()]
        if ausentes:
            raise RuntimeError(f"Arquivos SQL Gold ausentes: {ausentes}")

        tabelas_processadas = []

        for arquivo in arquivos:
            tabela = arquivo.stem.split("_", 1)[1]

            if tabela not in ORIGEM:
                raise RuntimeError(
                    f"Tabela não mapeada no construtor Gold: {tabela}"
                )

            origem = ORIGEM[tabela]
            tabela_origem = (
                f"{config.PROJECT}.{config.DS_SILVER}.{origem}"
            )
            tabela_destino = (
                f"{config.PROJECT}.{config.DS_GOLD_STG}.{tabela}"
            )

            with metrics.etapa(
                client,
                run_id,
                "gold",
                "build_staging",
                tabela,
            ) as reg:
                # Registra a quantidade de linhas da origem Silver.
                reg["linhas_entrada"] = (
                    client.get_table(tabela_origem).num_rows
                )

                # Substitui o marcador {project} pelo projeto configurado.
                sql = (
                    arquivo.read_text()
                    .format_map({"project": config.PROJECT})
                    .strip()
                    .rstrip(";")
                )

                job = client.query(sql)
                job.result()

                reg["job_id"] = job.job_id
                reg["bytes_processados"] = job.total_bytes_processed
                reg["linhas_saida"] = (
                    client.get_table(tabela_destino).num_rows
                )

            tabelas_processadas.append(tabela)

        print(
            f"Construção Gold staging concluída: "
            f"{len(tabelas_processadas)} tabelas."
        )
        print(f"Tabelas: {', '.join(tabelas_processadas)}")

    except Exception as exc:
        alerts.enviar_alerta(
            f"Gold (staging) FALHOU (run {run_id})",
            repr(exc),
        )
        raise


if __name__ == "__main__":
    main()
