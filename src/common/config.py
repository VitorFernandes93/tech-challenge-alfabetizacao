"""Configuração central: tudo vem de variáveis de ambiente (.env), nada fixo no código."""
import os
from pathlib import Path

from dotenv import load_dotenv

load_dotenv(Path(__file__).resolve().parents[2] / ".env")


def _obrigatoria(nome: str) -> str:
    valor = os.environ.get(nome, "").strip()
    if not valor:
        raise RuntimeError(f"Variável de ambiente obrigatória não definida: {nome} (veja .env.example)")
    return valor


PROJECT = _obrigatoria("GCP_PROJECT")
BQ_LOCATION = os.environ.get("BQ_LOCATION", "US")
BUCKET = _obrigatoria("GCS_BUCKET")
SOURCE_DATASET = _obrigatoria("SOURCE_DATASET")  # ex.: basedosdados.br_inep_avaliacao_alfabetizacao
ALERT_WEBHOOK_URL = os.environ.get("ALERT_WEBHOOK_URL", "").strip()

DS_BRONZE, DS_SILVER, DS_GOLD, DS_OPS = "bronze", "silver", "gold", "ops"

# Dataset intermediário da camada Gold.
DS_GOLD_STG = "gold_stg"
