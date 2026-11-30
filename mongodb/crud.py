from datetime import date, datetime, time, timezone
from math import isfinite

from pymongo.errors import DuplicateKeyError


CURSOS_VALIDOS = [
    "1B", "2B", "3B", "4B",
    "5B", "6B", "7B", "8B",
    "1M", "2M", "3M", "4M",
]
PROYECCION_MATRICULA = {"_id": 1, "id_estudiante": 1, "id_escuela": 1, "curso": 1, "anio": 1}


def _validar_entero_positivo(valor, campo):
    if type(valor) is not int or valor <= 0:
        raise ValueError(f"{campo} debe ser un entero positivo.")


def _validar_curso(curso):
    if curso not in CURSOS_VALIDOS:
        raise ValueError(f"El curso {curso!r} no es válido.")


def _clave_semestre(semestre):
    if type(semestre) is not int or semestre not in (1, 2):
        raise ValueError("El semestre debe ser 1 o 2.")
    return f"s{semestre}"


def _fecha_nacimiento_utc(fecha):
    if fecha is None:
        return None
    if isinstance(fecha, str):
        texto = fecha
        fecha = date.fromisoformat(texto)
        if fecha.isoformat() != texto:
            raise ValueError("La fecha de nacimiento debe tener el formato AAAA-MM-DD.")
    if not isinstance(fecha, date):
        raise ValueError("La fecha de nacimiento debe ser una fecha o una cadena AAAA-MM-DD.")
    return datetime.combine(fecha, time.min, tzinfo=timezone.utc)


def crear_estudiante(base, id_estudiante, nombres, apellidos, fecha_nacimiento=None):
    _validar_entero_positivo(id_estudiante, "El identificador del estudiante")
    if not isinstance(nombres, str) or not nombres.strip():
        raise ValueError("Los nombres del estudiante son obligatorios.")
    if not isinstance(apellidos, str) or not apellidos.strip():
        raise ValueError("Los apellidos del estudiante son obligatorios.")

    mensaje = f"Ya existe un estudiante con identificador {id_estudiante}."
    if base.estudiantes.find_one({"_id": id_estudiante}, {"_id": 1}) is not None:
        raise ValueError(mensaje)
    estudiante = {
        "_id": id_estudiante,
        "nombres": nombres,
        "apellidos": apellidos,
        "fecha_nacimiento": _fecha_nacimiento_utc(fecha_nacimiento),
    }
    try:
        return base.estudiantes.insert_one(estudiante).inserted_id
    except DuplicateKeyError as error:
        raise ValueError(mensaje) from error


def crear_matricula(base, id_matricula, id_estudiante, id_escuela, curso, anio):
    _validar_entero_positivo(id_matricula, "El identificador de la matrícula")
    _validar_entero_positivo(id_estudiante, "El identificador del estudiante")
    _validar_entero_positivo(id_escuela, "El identificador de la escuela")
    _validar_entero_positivo(anio, "El año académico")
    _validar_curso(curso)

    mensaje = f"Ya existe una matrícula con identificador {id_matricula}."
    if base.matriculas.find_one({"_id": id_matricula}, {"_id": 1}) is not None:
        raise ValueError(mensaje)
    if base.estudiantes.find_one({"_id": id_estudiante}, {"_id": 1}) is None:
        raise ValueError(f"El estudiante {id_estudiante} no existe.")
    if base.escuelas.find_one({"_id": id_escuela}, {"_id": 1}) is None:
        raise ValueError(f"La escuela {id_escuela} no existe.")
    if base.matriculas.find_one({"id_estudiante": id_estudiante, "anio": anio}, {"_id": 1}) is not None:
        raise ValueError(f"El estudiante {id_estudiante} ya tiene una matrícula en {anio}.")

    matricula = {
        "_id": id_matricula,
        "id_estudiante": id_estudiante,
        "id_escuela": id_escuela,
        "curso": curso,
        "anio": anio,
        "semestres": {
            "s1": {"diagnostico": None, "rendimientos": []},
            "s2": {"diagnostico": None, "rendimientos": []},
        },
    }
    try:
        return base.matriculas.insert_one(matricula).inserted_id
    except DuplicateKeyError as error:
        raise ValueError(mensaje) from error


def listar_escuelas(base):
    return list(base.escuelas.find().sort("_id"))


def listar_asignaturas(base, curso):
    _validar_curso(curso)
    return list(base.asignaturas.find({"curso": curso}).sort("_id"))


def listar_apoyos(base):
    return list(base.apoyos.find().sort("_id"))


def buscar_estudiante(base, id_estudiante):
    _validar_entero_positivo(id_estudiante, "El identificador del estudiante")
    return base.estudiantes.find_one({"_id": id_estudiante})


def listar_estudiantes(base):
    return list(base.estudiantes.find().sort("_id"))


def buscar_matricula(base, id_matricula):
    _validar_entero_positivo(id_matricula, "El identificador de la matrícula")
    return base.matriculas.find_one({"_id": id_matricula})


def _listar_matriculas(base, filtro, orden="_id"):
    return list(base.matriculas.find(filtro, PROYECCION_MATRICULA).sort(orden))


def listar_matriculas(base, anio):
    _validar_entero_positivo(anio, "El año académico")
    return _listar_matriculas(base, {"anio": anio})


def historial_estudiante(base, id_estudiante):
    _validar_entero_positivo(id_estudiante, "El identificador del estudiante")
    if base.estudiantes.find_one({"_id": id_estudiante}, {"_id": 1}) is None:
        raise ValueError(f"El estudiante {id_estudiante} no existe.")
    return _listar_matriculas(base, {"id_estudiante": id_estudiante}, orden="anio")


def _consultar_antecedente(base, id_matricula, semestre, campo):
    _validar_entero_positivo(id_matricula, "El identificador de la matrícula")
    clave = _clave_semestre(semestre)
    proyeccion = {f"semestres.{clave}.{campo}": 1, "_id": 0}
    matricula = base.matriculas.find_one({"_id": id_matricula}, proyeccion)
    if matricula is None:
        raise ValueError(f"La matrícula {id_matricula} no existe.")
    return matricula["semestres"][clave][campo]


def consultar_rendimientos(base, id_matricula, semestre):
    return _consultar_antecedente(base, id_matricula, semestre, "rendimientos")


def consultar_diagnostico(base, id_matricula, semestre):
    return _consultar_antecedente(base, id_matricula, semestre, "diagnostico")


def consultar_recomendaciones(base, id_matricula, semestre):
    _validar_entero_positivo(id_matricula, "El identificador de la matrícula")
    _clave_semestre(semestre)
    if base.matriculas.find_one({"_id": id_matricula}, {"_id": 1}) is None:
        raise ValueError(f"La matrícula {id_matricula} no existe.")
    filtro = {"id_matricula": id_matricula, "semestre": semestre}
    return list(base.recomendaciones.find(filtro).sort("_id"))


def total_recomendaciones(base):
    return base.recomendaciones.count_documents({})


def _validar_promedio(promedio):
    if type(promedio) not in (int, float) or not isfinite(promedio):
        raise ValueError("El promedio indicado debe ser un número finito.")


def buscar_matriculas_con_promedio_inferior(base, semestre, promedio=4.0):
    clave = _clave_semestre(semestre)
    _validar_promedio(promedio)
    filtro = {f"semestres.{clave}.rendimientos.promedio": {"$lt": promedio}}
    return _listar_matriculas(base, filtro)


def buscar_matriculas_con_promedio_minimo(base, semestre, promedio):
    clave = _clave_semestre(semestre)
    _validar_promedio(promedio)
    filtro = {f"semestres.{clave}.rendimientos.promedio": {"$gte": promedio}}
    return _listar_matriculas(base, filtro)


def consultar_rendimientos_inferiores(base, id_matricula, semestre, promedio=4.0):
    _validar_promedio(promedio)
    rendimientos = consultar_rendimientos(base, id_matricula, semestre)
    return [rendimiento for rendimiento in rendimientos if rendimiento["promedio"] < promedio]


def buscar_matriculas_por_cursos(base, cursos):
    if not isinstance(cursos, (list, tuple)) or not cursos:
        raise ValueError("Indica al menos un curso en una lista o tupla.")
    for curso in cursos:
        _validar_curso(curso)
    return _listar_matriculas(base, {"curso": {"$in": list(cursos)}})


def buscar_matriculas_por_escuela_y_anio(base, id_escuela, anio):
    _validar_entero_positivo(id_escuela, "El identificador de la escuela")
    _validar_entero_positivo(anio, "El año académico")
    filtro = {"$and": [{"id_escuela": id_escuela}, {"anio": anio}]}
    return _listar_matriculas(base, filtro)


def buscar_matriculas_con_nivel_socioeconomico_o_apoyo_bajo(base, semestre):
    clave = _clave_semestre(semestre)
    ruta = f"semestres.{clave}.diagnostico"
    filtro = {"$or": [{f"{ruta}.nivel_socioeconomico": "BAJO"},
                     {f"{ruta}.nivel_apoyo_hogar": "BAJO"}]}
    return _listar_matriculas(base, filtro)


if __name__ == "__main__":
    if __package__:
        from .conexion import conectar
    else:
        from conexion import conectar

    cliente, base = conectar()
    with cliente:
        for escuela in listar_escuelas(base):
            print(escuela)
