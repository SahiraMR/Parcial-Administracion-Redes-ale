import json
import logging
import time
import requests

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

app = FastAPI(title="Reenvio multinube AWS")

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s"
)

AZURE_URL = "http://172.16.16.40:8080/eventos"

class Evento(BaseModel):
    sensor_id: str
    temperatura: float

@app.get("/health")
def health():
    return {"estado": "activo", "servicio": "reenvio"}

@app.post("/eventos")
def reenviar(evento: Evento):
    inicio = time.monotonic()

    try:
        respuesta = requests.post(
            AZURE_URL,
            json=evento.model_dump(),
            timeout=10
        )

        respuesta.raise_for_status()

        latencia = round(
            (time.monotonic() - inicio) * 1000, 2
        )

        logging.info(
            "Reenvio exitoso sensor=%s latencia_multinube_ms=%s",
            evento.sensor_id,
            latencia
        )

        print(json.dumps({
            "tipo": "latencia_multinube",
            "latencia_ms": latencia
        }), flush=True)

        return {
            "reenvio": "AWS",
            "latencia_multinube_ms": latencia,
            "procesamiento": respuesta.json()
        }

    except requests.RequestException:
        logging.exception("Fallo de comunicacion AWS-Azure")

        raise HTTPException(
            status_code=502,
            detail="Motor de Azure no disponible"
        )
