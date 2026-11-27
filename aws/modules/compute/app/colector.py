import logging
import time
import requests

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

app = FastAPI(title="Colector de telemetria AWS")

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s"
)

REENVIO_URL = "http://172.16.0.40:8080/eventos"

class Evento(BaseModel):
    sensor_id: str
    temperatura: float

@app.get("/health")
def health():
    return {"estado": "activo", "servicio": "colector"}

@app.post("/eventos")
def recibir_evento(evento: Evento):
    inicio = time.monotonic()

    logging.info(
        "Evento recibido sensor=%s temperatura=%s",
        evento.sensor_id,
        evento.temperatura
    )

    try:
        respuesta = requests.post(
            REENVIO_URL,
            json=evento.model_dump(),
            timeout=15
        )

        respuesta.raise_for_status()

        latencia = round(
            (time.monotonic() - inicio) * 1000, 2
        )

        logging.info(
            "Evento procesado sensor=%s latencia_ms=%s",
            evento.sensor_id,
            latencia
        )

        return {
            "colector": "AWS",
            "latencia_ms": latencia,
            "resultado": respuesta.json()
        }

    except requests.RequestException:
        logging.exception("Error de comunicacion")

        raise HTTPException(
            status_code=502,
            detail="Error al reenviar el evento"
        )
