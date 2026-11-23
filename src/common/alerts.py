"""Alerta de falha por webhook (formato Discord)."""
import sys

import requests

from src.common import config


def enviar_alerta(titulo: str, detalhe: str = "") -> bool:
    mensagem = f"🚨 {titulo}\n{detalhe}"[:1900]
    if not config.ALERT_WEBHOOK_URL:
        print(f"[ALERTA NÃO ENVIADO - ALERT_WEBHOOK_URL vazio] {mensagem}", file=sys.stderr)
        return False
    try:
        resp = requests.post(config.ALERT_WEBHOOK_URL, json={"content": mensagem}, timeout=10)
        resp.raise_for_status()
        return True
    except requests.RequestException as exc:
        print(f"[FALHA AO ENVIAR ALERTA] {exc}", file=sys.stderr)
        return False


if __name__ == "__main__":
    ok = enviar_alerta("Teste de alerta do pipeline", "Se você recebeu esta mensagem, o alerta funciona.")
    sys.exit(0 if ok else 1)
