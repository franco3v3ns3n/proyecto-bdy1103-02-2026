from pymongo import MongoClient
from pymongo.errors import PyMongoError


URI = "mongodb://127.0.0.1:27017"
NOMBRE_BASE = "apoyo_educativo_ep3"


def conectar():
    cliente = MongoClient(URI, serverSelectionTimeoutMS=5000, tz_aware=True)
    try:
        cliente.admin.command("ping")
    except PyMongoError:
        cliente.close()
        raise
    return cliente, cliente[NOMBRE_BASE]


if __name__ == "__main__":
    try:
        cliente, base = conectar()
        with cliente:
            print(f"Ping correcto. Base seleccionada: {base.name}.")
    except PyMongoError as error:
        raise SystemExit(f"Error de conexión: {error}") from None
