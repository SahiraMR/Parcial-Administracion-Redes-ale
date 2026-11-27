#!/usr/bin/env python3
"""Activación posterior al despliegue; ejecutar desde la carpeta azure."""
import getpass
import json
import os
import re
import subprocess


def output(name):
    return subprocess.check_output(["terraform", "output", "-raw", name], text=True).strip()


def main():
    group = output("resource_group_name")
    host = output("postgresql_fqdn")
    db = output("database_name")
    vm = output("processing_vm_id").rsplit("/", 1)[-1]
    for value in (host, db):
        if not re.fullmatch(r"[A-Za-z0-9.-]+", value):
            raise SystemExit("Valor de salida inesperado")
    password = os.environ.get("TF_VAR_database_password") or getpass.getpass("Contraseña PostgreSQL utilizada en Terraform: ")
    if not re.fullmatch(r"[A-Za-z0-9!@%_+=.-]+", password):
        raise SystemExit("Usar una contraseña compatible con el archivo de entorno (sin espacios ni comillas).")
    script = r"""set -e
cloud-init status --wait
[ -n "${dbpassword:-}" ]
umask 077
printf 'DB_HOST=%s\nDB_NAME=%s\nDB_USER=parcialadmin\nDB_PASSWORD=%s\n' 'HOST_VALUE' 'DB_VALUE' "$dbpassword" > /etc/telemetria.env
chmod 600 /etc/telemetria.env
set -a
. /etc/telemetria.env
set +a
/opt/telemetria/venv/bin/python - <<'PYDB'
import os, psycopg2
with psycopg2.connect(host=os.environ['DB_HOST'], dbname=os.environ['DB_NAME'], user=os.environ['DB_USER'], password=os.environ['DB_PASSWORD'], sslmode='require', connect_timeout=10) as conn:
    with conn.cursor() as cur:
        cur.execute('SELECT 1')
        assert cur.fetchone() == (1,)
print('Autenticacion PostgreSQL: CORRECTA')
PYDB
systemctl restart telemetria
sleep 3
systemctl is-active telemetria
curl --fail --silent --show-error http://127.0.0.1:8080/health
""".replace("HOST_VALUE", host).replace("DB_VALUE", db)
    location = subprocess.check_output(["az", "vm", "show", "-g", group, "-n", vm, "--query", "location", "-o", "tsv"], text=True).strip()
    name = "autenticar-postgresql"
    subprocess.run(["az", "vm", "run-command", "create", "-g", group, "--vm-name", vm, "--name", name, "--location", location, "--script", script, "--protected-parameters", "dbpassword="+password, "--output", "none"], check=True)
    result = json.loads(subprocess.check_output(["az", "vm", "run-command", "show", "-g", group, "--vm-name", vm, "--name", name, "--expand", "instanceView", "--query", "instanceView", "-o", "json"], text=True))
    print("Estado:", result.get("executionState"), "Código:", result.get("exitCode"))
    if result.get("exitCode") != 0 or result.get("executionState") != "Succeeded":
        raise SystemExit("La activación no terminó correctamente; revisar Run Command.")
    print(result.get("output", ""))


if __name__ == "__main__":
    main()
