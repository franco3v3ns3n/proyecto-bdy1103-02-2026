import json
from datetime import datetime, timezone
from pathlib import Path

from pymongo.errors import PyMongoError

from conexion import conectar


CARPETA_DATOS = Path(__file__).resolve().parent / "datos"
COLECCIONES = ("escuelas", "estudiantes", "asignaturas", "apoyos", "matriculas", "recomendaciones")


def leer_datos():
    datos = {}
    for nombre in COLECCIONES:
        ruta = CARPETA_DATOS / f"{nombre}.json"
        with ruta.open(encoding="utf-8") as archivo:
            documentos = json.load(archivo)
        if not isinstance(documentos, list) or any(not isinstance(doc, dict) for doc in documentos):
            raise ValueError(f"{ruta.name} debe contener un arreglo de documentos.")
        datos[nombre] = documentos
    if datos["recomendaciones"]:
        raise ValueError("recomendaciones.json debe contener un arreglo vacío.")
    return datos


def comprobar_destino_vacio(base):
    existentes = {info["name"]: info["type"] for info in base.list_collections()}
    inesperadas = sorted(nombre for nombre, tipo in existentes.items()
                         if nombre not in COLECCIONES or tipo != "collection")
    if inesperadas:
        raise ValueError(f"Carga detenida. Colecciones o vistas inesperadas: {', '.join(inesperadas)}.")

    ocupadas = [nombre for nombre in COLECCIONES if nombre in existentes
                and base[nombre].find_one({}, {"_id": 1}) is not None]
    if ocupadas:
        raise ValueError(f"Carga detenida. Ya contienen documentos: {', '.join(ocupadas)}.")
    return existentes


def cargar_datos(base, datos):
    existentes = comprobar_destino_vacio(base)
    for estudiante in datos["estudiantes"]:
        fecha = estudiante["fecha_nacimiento"]
        if fecha is not None:
            estudiante["fecha_nacimiento"] = datetime.strptime(fecha, "%Y-%m-%d").replace(
                tzinfo=timezone.utc
            )

    for nombre in COLECCIONES:
        documentos = datos[nombre]
        try:
            if documentos:
                base[nombre].insert_many(documentos)
            elif nombre not in existentes:
                base.create_collection(nombre)
        except Exception as error:
            raise RuntimeError(f"Error al cargar {nombre}. La carga puede ser parcial. {error}") from error
        print(f"{nombre}: {len(documentos)} documentos cargados.")


def ejecutar_carga():
    datos = leer_datos()
    cliente, base = conectar()
    with cliente:
        cargar_datos(base, datos)


if __name__ == "__main__":
    try:
        ejecutar_carga()
    except (KeyError, OSError, PyMongoError, RuntimeError, TypeError, ValueError) as error:
        raise SystemExit(f"No se completó la carga. {error}") from None
