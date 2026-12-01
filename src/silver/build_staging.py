"""Silver (parte 1): constrói as tabelas tratadas em STAGING (dataset silver_stg).

Lê da Bronze somente a carga vigente de cada tabela (última execução com SUCESSO em
ops.metricas_execucao), nunca a Bronze inteira. Nada é publicado em `silver` nesta etapa.

Uso:  python -m src.silver.build_staging
"""
from pathlib import Path

from google.cloud import bigquery

from src.common import alerts, config, metrics

SQL_DIR = Path(__file__).resolve().parents[2] / "sql" / "silver"
BRONZE = ["alunos", "municipio", "uf", "dicionario",
          "meta_alfabetizacao_brasil", "meta_alfabetizacao_uf", "meta_alfabetizacao_municipio"]
# tabela Silver -> tabela Bronze de onde vem (para registrar linhas de entrada)
ORIGEM = {"alunos": "alunos", "resultado_municipio": "municipio", "resultado_uf": "uf",
          "dim_rede": "dicionario", "meta_brasil": "meta_alfabetizacao_brasil",
          "meta_uf": "meta_alfabetizacao_uf", "meta_municipio": "meta_alfabetizacao_municipio"}


def cargas_vigentes(client) -> dict:
    """Para cada tabela Bronze: (run_id, linhas) da última carga com SUCESSO."""
    sql = (f"SELECT tabela, ARRAY_AGG(STRUCT(run_id, linhas_saida) ORDER BY inicio DESC LIMIT 1)[OFFSET(0)] AS ult "
           f"FROM `{metrics.TABELA}` WHERE pipeline='bronze' AND etapa='carga_bronze' AND status='SUCESSO' "
           f"GROUP BY tabela")
    cargas = {r.tabela: (r.ult["run_id"], r.ult["linhas_saida"]) for r in client.query(sql).result()}
    faltando = [t for t in BRONZE if t not in cargas]
    if faltando:
        raise RuntimeError(f"Sem carga Bronze bem-sucedida para: {faltando}")
    return cargas


def fontes_bronze(cargas: dict) -> dict:
    """Subconsulta que isola UMA carga (partição do dia + run_id) de cada tabela Bronze."""
    fontes = {"project": config.PROJECT}
    for tabela, (run_id, _) in cargas.items():
        dia = f"{run_id[:4]}-{run_id[4:6]}-{run_id[6:8]}"
        fontes[f"bronze_{tabela}"] = (f"(SELECT * FROM `{config.PROJECT}.{config.DS_BRONZE}.{tabela}` "
                                      f"WHERE DATE(_ingested_at) = DATE '{dia}' AND _run_id = '{run_id}')")
    return fontes


def main() -> None:
    client = bigquery.Client(project=config.PROJECT, location=config.BQ_LOCATION)
    metrics.garantir_tabela(client)
    ds = bigquery.Dataset(f"{config.PROJECT}.silver_stg")
    ds.location = config.BQ_LOCATION
    client.create_dataset(ds, exists_ok=True)

    run_id = metrics.novo_run_id()
    print(f"run_id={run_id}")
    try:
        cargas = cargas_vigentes(client)
        for t, (rid, n) in cargas.items():
            print(f"  bronze.{t}: carga {rid} ({n} linhas)")
        fontes = fontes_bronze(cargas)

        for arquivo in sorted(SQL_DIR.glob("*.sql")):
            tabela = arquivo.stem.split("_", 1)[1]  # 04_resultado_municipio -> resultado_municipio
            with metrics.etapa(client, run_id, "silver", "build_staging", tabela) as reg:
                origem = ORIGEM.get(tabela)
                reg["linhas_entrada"] = cargas[origem][1] if origem else None
                sql = arquivo.read_text().format_map(fontes).strip().rstrip(";")  # 1 instrução, sem modo script
                job = client.query(sql)
                job.result()
                reg["job_id"] = job.job_id
                reg["bytes_processados"] = job.total_bytes_processed
                reg["linhas_saida"] = client.get_table(f"{config.PROJECT}.silver_stg.{tabela}").num_rows
    except Exception as exc:
        alerts.enviar_alerta(f"Silver (staging) FALHOU (run {run_id})", repr(exc))
        raise


if __name__ == "__main__":
    main()
