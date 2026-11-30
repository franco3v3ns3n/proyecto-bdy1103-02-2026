from collections import Counter
from datetime import datetime, time, timedelta

from pymongo.errors import PyMongoError

from cargar_datos import COLECCIONES, leer_datos
from conexion import conectar


CANTIDADES = {
    "escuelas": 3,
    "estudiantes": 195,
    "asignaturas": 36,
    "apoyos": 74,
    "matriculas": 351,
    "recomendaciones": 0,
}


def comprobar(condicion, mensaje):
    if not condicion:
        raise ValueError(mensaje)


def consultar_colecciones(base):
    existentes = {info["name"]: info["type"] for info in base.list_collections()}
    comprobar(existentes == dict.fromkeys(COLECCIONES, "collection"),
              f"Se esperaban seis colecciones. Se encontraron: {existentes}.")
    print("Están presentes las seis colecciones previstas.")

    colecciones = {}
    for nombre in COLECCIONES:
        documentos = list(base[nombre].find({}))
        comprobar(len(documentos) == CANTIDADES[nombre],
                  f"{nombre}: se esperaban {CANTIDADES[nombre]} documentos, hay {len(documentos)}.")
        indice = {doc["_id"]: doc for doc in documentos}
        comprobar(len(indice) == len(documentos), f"Hay identificadores duplicados en {nombre}.")
        colecciones[nombre] = indice
        print(f"{nombre}: {len(documentos)} documentos.")

    total = sum(len(indice) for indice in colecciones.values())
    comprobar(total == 659, f"Se esperaban 659 documentos raíz, hay {total}.")
    print(f"Total: {total} documentos raíz con identificadores únicos por colección.")
    return colecciones


def verificar_apoyos(apoyos, asignaturas):
    tipos = Counter(apoyo["tipo_apoyo"] for apoyo in apoyos.values())
    esperados = {"TUTORIA": 36, "MATERIAL_EDUCATIVO": 36, "MENTORIA": 1, "APOYO_TECNOLOGICO": 1}
    comprobar(tipos == esperados, f"Distribución de apoyos esperada: {esperados}. Encontrada: {dict(tipos)}.")
    for id_apoyo, apoyo in apoyos.items():
        if apoyo["tipo_apoyo"] in ("MENTORIA", "APOYO_TECNOLOGICO"):
            comprobar("id_asignatura" not in apoyo, f"El apoyo transversal {id_apoyo} incluye id_asignatura.")
        else:
            comprobar(apoyo.get("id_asignatura") in asignaturas,
                      f"El apoyo {id_apoyo} referencia una asignatura inexistente.")
    print(f"Distribución de apoyos: {dict(tipos)}. Referencias y campos transversales correctos.")


def verificar_matriculas(colecciones):
    matriculas = colecciones["matriculas"]
    asignaturas = colecciones["asignaturas"]
    anios = Counter(matricula["anio"] for matricula in matriculas.values())
    comprobar(anios == {2025: 175, 2026: 176}, f"Distribución de matrículas inesperada: {dict(anios)}.")
    ids_diagnosticos = []
    ids_rendimientos = []

    for id_matricula, matricula in matriculas.items():
        comprobar(matricula["id_estudiante"] in colecciones["estudiantes"],
                  f"La matrícula {id_matricula} referencia un estudiante inexistente.")
        comprobar(matricula["id_escuela"] in colecciones["escuelas"],
                  f"La matrícula {id_matricula} referencia una escuela inexistente.")
        semestres = matricula["semestres"]
        comprobar(isinstance(semestres, dict) and set(semestres) == {"s1", "s2"},
                  f"La matrícula {id_matricula} debe contener s1 y s2.")

        for nombre_semestre, semestre in semestres.items():
            ubicacion = f"matrícula {id_matricula}, {nombre_semestre}"
            comprobar(isinstance(semestre, dict) and set(semestre) == {"diagnostico", "rendimientos"},
                      f"Faltan o sobran campos en {ubicacion}.")
            diagnostico = semestre["diagnostico"]
            if diagnostico is not None:
                ids_diagnosticos.append(diagnostico["id_diagnostico"])
            rendimientos = semestre["rendimientos"]
            comprobar(isinstance(rendimientos, list), f"Los rendimientos de {ubicacion} deben ser un arreglo.")
            asignaturas_semestre = set()
            for rendimiento in rendimientos:
                ids_rendimientos.append(rendimiento["id_rendimiento"])
                id_asignatura = rendimiento["id_asignatura"]
                comprobar(id_asignatura in asignaturas, f"Asignatura {id_asignatura} inexistente en {ubicacion}.")
                comprobar(asignaturas[id_asignatura]["curso"] == matricula["curso"],
                          f"Curso incompatible para la asignatura {id_asignatura} en {ubicacion}.")
                comprobar(id_asignatura not in asignaturas_semestre,
                          f"Rendimiento repetido para la asignatura {id_asignatura} en {ubicacion}.")
                asignaturas_semestre.add(id_asignatura)

    for tipo, identificadores, cantidad in (("Diagnósticos", ids_diagnosticos, 702),
                                           ("Rendimientos", ids_rendimientos, 2106)):
        comprobar(len(identificadores) == cantidad,
                  f"{tipo}: se esperaban {cantidad}, hay {len(identificadores)}.")
        comprobar(len(set(identificadores)) == cantidad, f"Hay identificadores duplicados en {tipo.lower()}.")
        print(f"{tipo} embebidos: {cantidad}, con identificadores únicos.")
    print(f"Matrículas por año: {dict(sorted(anios.items()))}. Semestres, referencias y cursos correctos.")


def normalizar_fechas(estudiantes):
    for identificador, estudiante in estudiantes.items():
        fecha = estudiante["fecha_nacimiento"]
        if fecha is not None:
            comprobar(isinstance(fecha, datetime) and fecha.utcoffset() == timedelta(0)
                      and fecha.time() == time.min,
                      f"La fecha de nacimiento de {identificador} debe ser una fecha BSON a medianoche UTC.")
            estudiante["fecha_nacimiento"] = fecha.date().isoformat()
    print("Fechas de nacimiento verificadas como fechas BSON a medianoche UTC o valores nulos.")


def comparar_con_json(colecciones, datos_json):
    for nombre in COLECCIONES:
        esperados = {doc["_id"]: doc for doc in datos_json[nombre]}
        comprobar(len(esperados) == len(datos_json[nombre]),
                  f"Hay identificadores duplicados en {nombre}.json.")
        guardados = colecciones[nombre]
        faltantes = esperados.keys() - guardados.keys()
        adicionales = guardados.keys() - esperados.keys()
        distintos = [identificador for identificador in esperados.keys() & guardados.keys()
                     if esperados[identificador] != guardados[identificador]]
        comprobar(not (faltantes or adicionales or distintos),
                  f"{nombre} difiere del JSON. IDs faltantes: {list(faltantes)[:5]}. "
                  f"IDs adicionales: {list(adicionales)[:5]}. IDs con contenido distinto: {distintos[:5]}.")
    print("El contenido de las seis colecciones coincide con los JSON.")


def ejecutar_verificacion():
    datos_json = leer_datos()
    cliente, base = conectar()
    with cliente:
        colecciones = consultar_colecciones(base)
        verificar_apoyos(colecciones["apoyos"], colecciones["asignaturas"])
        verificar_matriculas(colecciones)
        normalizar_fechas(colecciones["estudiantes"])
        comparar_con_json(colecciones, datos_json)
    print("Verificación de la migración completada.")


if __name__ == "__main__":
    try:
        ejecutar_verificacion()
    except (KeyError, OSError, PyMongoError, TypeError, ValueError) as error:
        raise SystemExit(f"La verificación falló. {error}") from None
