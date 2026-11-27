import os
import logging
import time
import psycopg2

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

app = FastAPI(title="Motor de reglas Azure")

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s"
)

UMBRAL_TEMPERATURA = 70.0

class Evento(BaseModel):
    sensor_id: str
    temperatura: float

def conectar():
    return psycopg2.connect(
        host=os.environ["DB_HOST"],
        port=5432,
        dbname=os.environ["DB_NAME"],
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        sslmode="require",
        connect_timeout=5
    )

@app.get("/health")
def health():
    return {
        "estado": "activo",
        "servicio": "motor"
    }

@app.post("/eventos")
def procesar(evento: Evento):
    inicio = time.monotonic()

    alerta = evento.temperatura >= UMBRAL_TEMPERATURA
    estado = "ALERTA" if alerta else "NORMAL"

    try:
        conexion = conectar()

        try:
            with conexion:
                with conexion.cursor() as cursor:
                    cursor.execute("""
                        CREATE TABLE IF NOT EXISTS eventos (
                            id SERIAL PRIMARY KEY,
                            sensor_id VARCHAR(100),
                            temperatura DOUBLE PRECISION,
                            estado VARCHAR(20),
                            fecha TIMESTAMPTZ DEFAULT NOW()
                        )
                    """)

                    cursor.execute("""
                        INSERT INTO eventos
                        (sensor_id, temperatura, estado)
                        VALUES (%s, %s, %s)
                        RETURNING id
                    """, (
                        evento.sensor_id,
                        evento.temperatura,
                        estado
                    ))

                    evento_id = cursor.fetchone()[0]
        finally:
            conexion.close()

        latencia = round(
            (time.monotonic() - inicio) * 1000, 2
        )

        logging.info(
            "Evento almacenado id=%s sensor=%s estado=%s latencia_ms=%s",
            evento_id,
            evento.sensor_id,
            estado,
            latencia
        )

        return {
            "nube": "Azure",
            "evento_id": evento_id,
            "sensor_id": evento.sensor_id,
            "temperatura": evento.temperatura,
            "estado": estado,
            "alerta": alerta,
            "almacenado": True,
            "latencia_ms": latencia
        }

    except Exception:
        logging.exception("Error de procesamiento o almacenamiento")

        raise HTTPException(
            status_code=500,
            detail="Error al procesar el evento"
        )
