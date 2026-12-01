from datetime import date, datetime, time, timezone
from math import isfinite

from pymongo.errors import DuplicateKeyError


CURSOS_VALIDOS = [
    "1B", "2B", "3B", "4B",
    "5B", "6B", "7B", "8B",
    "1M", "2M", "3M", "4M",
]
# La proyección básica excluye los antecedentes embebidos de ambos semestres.
PROYECCION_MATRICULA = {"_id": 1, "id_estudiante": 1, "id_escuela": 1, "curso": 1, "anio": 1}


# Validaciones auxiliares y conversión de fechas

def _validar_entero_positivo(valor, campo):
    """Valida un entero positivo dentro del rango de MongoDB, excluyendo booleanos."""
    if not isinstance(valor, int) or isinstance(valor, bool) or valor <= 0:
        raise ValueError(f"{campo} debe ser un entero positivo.")
    if valor >= 2**63:
        raise ValueError(f"{campo} excede el rango de enteros de MongoDB.")


def _validar_curso(curso):
    """Comprueba que el código de curso pertenezca al catálogo permitido."""
    if curso not in CURSOS_VALIDOS:
        raise ValueError(f"El curso {curso!r} no es válido.")


def _clave_semestre(semestre):
    """Valida el semestre y devuelve su clave documental, s1 o s2."""
    if type(semestre) is not int or semestre not in (1, 2):
        raise ValueError("El semestre debe ser 1 o 2.")
    return f"s{semestre}"


def _fecha_nacimiento_utc(fecha):
    """Convierte una fecha válida a medianoche UTC o conserva el valor nulo."""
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


# Creación de estudiantes y matrículas

def crear_estudiante(base, id_estudiante, nombres, apellidos, fecha_nacimiento=None):
    """Inserta un estudiante con identificador único y devuelve su ID."""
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
    """Registra una matrícula anual válida con ambos semestres inicialmente vacíos."""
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

    # Cada matrícula anual contiene dos espacios semestrales con antecedentes propios.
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


# Consultas básicas y antecedentes semestrales

def listar_escuelas(base):
    """Devuelve las escuelas ordenadas por identificador."""
    return list(base.escuelas.find().sort("_id"))


def listar_asignaturas(base, curso):
    """Devuelve las asignaturas del curso indicado, ordenadas por identificador."""
    _validar_curso(curso)
    return list(base.asignaturas.find({"curso": curso}).sort("_id"))


def listar_apoyos(base):
    """Devuelve el catálogo de apoyos ordenado por identificador."""
    return list(base.apoyos.find().sort("_id"))


def buscar_estudiante(base, id_estudiante):
    """Busca un estudiante por ID y devuelve None si no existe."""
    _validar_entero_positivo(id_estudiante, "El identificador del estudiante")
    return base.estudiantes.find_one({"_id": id_estudiante})


def listar_estudiantes(base):
    """Devuelve todos los estudiantes ordenados por identificador."""
    return list(base.estudiantes.find().sort("_id"))


def buscar_matricula(base, id_matricula):
    """Busca una matrícula completa por ID y devuelve None si no existe."""
    _validar_entero_positivo(id_matricula, "El identificador de la matrícula")
    return base.matriculas.find_one({"_id": id_matricula})


def _listar_matriculas(base, filtro, orden="_id"):
    """Aplica un filtro y devuelve las matrículas con la proyección básica y el orden indicado."""
    return list(base.matriculas.find(filtro, PROYECCION_MATRICULA).sort(orden))


def listar_matriculas(base, anio):
    """Lista los datos básicos de las matrículas de un año académico."""
    _validar_entero_positivo(anio, "El año académico")
    return _listar_matriculas(base, {"anio": anio})


def historial_estudiante(base, id_estudiante):
    """Devuelve las matrículas de un estudiante existente, ordenadas por año."""
    _validar_entero_positivo(id_estudiante, "El identificador del estudiante")
    if base.estudiantes.find_one({"_id": id_estudiante}, {"_id": 1}) is None:
        raise ValueError(f"El estudiante {id_estudiante} no existe.")
    return _listar_matriculas(base, {"id_estudiante": id_estudiante}, orden="anio")


def _consultar_antecedente(base, id_matricula, semestre, campo):
    """Recupera únicamente el campo solicitado del semestre de una matrícula existente."""
    _validar_entero_positivo(id_matricula, "El identificador de la matrícula")
    clave = _clave_semestre(semestre)
    # La proyección recupera solo el antecedente solicitado, sin traer toda la matrícula.
    proyeccion = {f"semestres.{clave}.{campo}": 1, "_id": 0}
    matricula = base.matriculas.find_one({"_id": id_matricula}, proyeccion)
    if matricula is None:
        raise ValueError(f"La matrícula {id_matricula} no existe.")
    return matricula["semestres"][clave][campo]


def consultar_rendimientos(base, id_matricula, semestre):
    """Devuelve el arreglo de rendimientos del semestre indicado."""
    return _consultar_antecedente(base, id_matricula, semestre, "rendimientos")


def consultar_diagnostico(base, id_matricula, semestre):
    """Devuelve el diagnóstico del semestre o None si aún no está registrado."""
    return _consultar_antecedente(base, id_matricula, semestre, "diagnostico")


def consultar_recomendaciones(base, id_matricula, semestre):
    """Lista los apoyos recomendados a una matrícula existente en un semestre."""
    _validar_entero_positivo(id_matricula, "El identificador de la matrícula")
    _clave_semestre(semestre)
    if base.matriculas.find_one({"_id": id_matricula}, {"_id": 1}) is None:
        raise ValueError(f"La matrícula {id_matricula} no existe.")
    filtro = {"id_matricula": id_matricula, "semestre": semestre}
    return list(base.recomendaciones.find(filtro).sort("_id"))


def total_recomendaciones(base):
    """Cuenta todos los documentos de recomendaciones almacenados."""
    return base.recomendaciones.count_documents({})


# Consultas con operadores

def _validar_promedio(promedio):
    """Valida un umbral numérico finito y representable para las consultas."""
    if (not isinstance(promedio, (int, float)) or isinstance(promedio, bool)
            or (isinstance(promedio, float) and not isfinite(promedio))):
        raise ValueError("El promedio indicado debe ser un número finito.")
    if isinstance(promedio, int) and not -(2**63) <= promedio < 2**63:
        raise ValueError("El promedio indicado excede el rango de enteros de MongoDB.")


def buscar_matriculas_con_promedio_inferior(base, semestre, promedio=4.0):
    """Busca matrículas con al menos un promedio semestral inferior al umbral ($lt)."""
    clave = _clave_semestre(semestre)
    _validar_promedio(promedio)
    filtro = {f"semestres.{clave}.rendimientos.promedio": {"$lt": promedio}}
    return _listar_matriculas(base, filtro)


def buscar_matriculas_con_promedio_minimo(base, semestre, promedio):
    """Busca matrículas con al menos un promedio semestral igual o superior al umbral ($gte)."""
    clave = _clave_semestre(semestre)
    _validar_promedio(promedio)
    filtro = {f"semestres.{clave}.rendimientos.promedio": {"$gte": promedio}}
    return _listar_matriculas(base, filtro)


def consultar_rendimientos_inferiores(base, id_matricula, semestre, promedio=4.0):
    """Devuelve solo los rendimientos de la matrícula inferiores al umbral indicado."""
    _validar_promedio(promedio)
    # A diferencia de la búsqueda de matrículas, se filtran los elementos del arreglo.
    rendimientos = consultar_rendimientos(base, id_matricula, semestre)
    return [rendimiento for rendimiento in rendimientos if rendimiento["promedio"] < promedio]


def buscar_matriculas_por_cursos(base, cursos):
    """Busca matrículas de cualquiera de los cursos indicados mediante $in."""
    if not isinstance(cursos, (list, tuple)) or not cursos:
        raise ValueError("Indica al menos un curso en una lista o tupla.")
    for curso in cursos:
        _validar_curso(curso)
    return _listar_matriculas(base, {"curso": {"$in": list(cursos)}})


def buscar_matriculas_por_escuela_y_anio(base, id_escuela, anio):
    """Busca matrículas que coincidan con la escuela y el año mediante $and."""
    _validar_entero_positivo(id_escuela, "El identificador de la escuela")
    _validar_entero_positivo(anio, "El año académico")
    filtro = {"$and": [{"id_escuela": id_escuela}, {"anio": anio}]}
    return _listar_matriculas(base, filtro)


def buscar_matriculas_con_nivel_socioeconomico_o_apoyo_bajo(base, semestre):
    """Busca matrículas con nivel socioeconómico o apoyo en el hogar BAJO mediante $or."""
    clave = _clave_semestre(semestre)
    ruta = f"semestres.{clave}.diagnostico"
    filtro = {"$or": [{f"{ruta}.nivel_socioeconomico": "BAJO"},
                     {f"{ruta}.nivel_apoyo_hogar": "BAJO"}]}
    return _listar_matriculas(base, filtro)


# Distingue los campos omitidos de los valores explícitos, incluido None.
_SIN_CAMBIO = object()


# Actualización y eliminación de estudiantes

def actualizar_estudiante(base, id_estudiante, *, nombres=_SIN_CAMBIO, apellidos=_SIN_CAMBIO,
                          fecha_nacimiento=_SIN_CAMBIO):
    """Modifica únicamente los campos indicados de un estudiante y devuelve modified_count."""
    _validar_entero_positivo(id_estudiante, "El identificador del estudiante")
    cambios = {}
    for campo, valor in (("nombres", nombres), ("apellidos", apellidos)):
        if valor is not _SIN_CAMBIO:
            if not isinstance(valor, str) or not valor.strip():
                raise ValueError(f"El campo {campo} debe contener texto.")
            cambios[campo] = valor
    if fecha_nacimiento is not _SIN_CAMBIO:
        cambios["fecha_nacimiento"] = _fecha_nacimiento_utc(fecha_nacimiento)
    if not cambios:
        raise ValueError("Indica al menos un campo para actualizar.")

    resultado = base.estudiantes.update_one({"_id": id_estudiante}, {"$set": cambios})
    if resultado.matched_count == 0:
        raise ValueError(f"El estudiante {id_estudiante} no existe.")
    return resultado.modified_count


def eliminar_estudiante(base, id_estudiante):
    """Elimina un estudiante existente solo si no tiene matrículas asociadas."""
    if buscar_estudiante(base, id_estudiante) is None:
        raise ValueError(f"El estudiante {id_estudiante} no existe.")
    if base.matriculas.find_one({"id_estudiante": id_estudiante}, {"_id": 1}) is not None:
        raise ValueError(f"El estudiante {id_estudiante} tiene matrículas asociadas.")
    return base.estudiantes.delete_one({"_id": id_estudiante}).deleted_count


# Gestión de rendimientos académicos

def _validar_promedio_academico(promedio):
    """Comprueba que el promedio sea numérico y esté entre 1 y 7, inclusive."""
    if not isinstance(promedio, (int, float)) or isinstance(promedio, bool) or not 1 <= promedio <= 7:
        raise ValueError("El promedio académico debe ser un número finito entre 1 y 7.")


def _existe_identificador_embebido(base, ruta, identificador):
    """Comprueba si un ID de rendimiento o diagnóstico existe en alguno de los semestres."""
    filtro = {"$or": [{f"semestres.{clave}.{ruta}": identificador} for clave in ("s1", "s2")]}
    return base.matriculas.find_one(filtro, {"_id": 1}) is not None


def agregar_rendimiento(base, id_matricula, semestre, id_rendimiento, id_asignatura, promedio):
    """Incorpora un rendimiento válido al semestre, sin duplicar ID ni asignatura."""
    clave = _clave_semestre(semestre)
    _validar_entero_positivo(id_rendimiento, "El identificador del rendimiento")
    _validar_entero_positivo(id_asignatura, "El identificador de la asignatura")
    _validar_promedio_academico(promedio)

    matricula = buscar_matricula(base, id_matricula)
    if matricula is None:
        raise ValueError(f"La matrícula {id_matricula} no existe.")
    asignatura = base.asignaturas.find_one({"_id": id_asignatura}, {"curso": 1})
    if asignatura is None:
        raise ValueError(f"La asignatura {id_asignatura} no existe.")
    if asignatura["curso"] != matricula["curso"]:
        raise ValueError(f"La asignatura {id_asignatura} no corresponde al curso de la matrícula.")
    if _existe_identificador_embebido(base, "rendimientos.id_rendimiento", id_rendimiento):
        raise ValueError(f"Ya existe un rendimiento con identificador {id_rendimiento}.")

    rendimiento = {
        "id_rendimiento": id_rendimiento,
        "id_asignatura": id_asignatura,
        "promedio": float(promedio),
    }
    ruta = f"semestres.{clave}.rendimientos"
    # El filtro evita repetir una asignatura dentro del mismo semestre.
    filtro = {"_id": id_matricula, f"{ruta}.id_asignatura": {"$ne": id_asignatura}}
    resultado = base.matriculas.update_one(filtro, {"$push": {ruta: rendimiento}})
    if resultado.matched_count == 0:
        raise ValueError(f"La asignatura {id_asignatura} ya tiene un rendimiento en {clave} "
                         f"o la matrícula {id_matricula} dejó de existir.")
    return id_rendimiento


def _posicion_rendimiento(base, id_matricula, semestre, id_rendimiento):
    """Localiza la posición de un rendimiento en el arreglo del semestre."""
    _validar_entero_positivo(id_rendimiento, "El identificador del rendimiento")
    for posicion, rendimiento in enumerate(consultar_rendimientos(base, id_matricula, semestre)):
        if rendimiento["id_rendimiento"] == id_rendimiento:
            return posicion
    raise ValueError(f"El rendimiento {id_rendimiento} no existe en el semestre indicado.")


def actualizar_promedio(base, id_matricula, semestre, id_rendimiento, promedio):
    """Modifica el promedio de un rendimiento específico y devuelve modified_count."""
    _validar_promedio_academico(promedio)
    clave = _clave_semestre(semestre)
    posicion = _posicion_rendimiento(base, id_matricula, semestre, id_rendimiento)
    ruta = f"semestres.{clave}.rendimientos.{posicion}"
    # Comprueba que el rendimiento siga en la posición localizada antes de actualizar.
    filtro = {"_id": id_matricula, f"{ruta}.id_rendimiento": id_rendimiento}
    resultado = base.matriculas.update_one(filtro, {"$set": {f"{ruta}.promedio": float(promedio)}})
    if resultado.matched_count == 0:
        raise ValueError(f"El rendimiento {id_rendimiento} ya no está en la posición consultada.")
    return resultado.modified_count


def eliminar_rendimiento(base, id_matricula, semestre, id_rendimiento):
    """Retira un rendimiento del arreglo semestral y devuelve modified_count."""
    clave = _clave_semestre(semestre)
    _posicion_rendimiento(base, id_matricula, semestre, id_rendimiento)
    ruta = f"semestres.{clave}.rendimientos"
    filtro = {"_id": id_matricula, f"{ruta}.id_rendimiento": id_rendimiento}
    # $pull retira el elemento del arreglo sin eliminar el documento de matrícula.
    resultado = base.matriculas.update_one(filtro, {"$pull": {ruta: {"id_rendimiento": id_rendimiento}}})
    if resultado.matched_count == 0:
        raise ValueError(f"El rendimiento {id_rendimiento} ya no existe en el semestre indicado.")
    return resultado.modified_count


# Gestión de diagnósticos

def _validar_nivel_diagnostico(campo, valor):
    """Comprueba que el nivel de diagnóstico sea BAJO, MEDIO o ALTO."""
    if valor not in ("BAJO", "MEDIO", "ALTO"):
        raise ValueError(f"El campo {campo} debe ser BAJO, MEDIO o ALTO.")


def registrar_diagnostico(base, id_matricula, semestre, id_diagnostico,
                          nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos):
    """Registra un diagnóstico en un semestre que aún no lo tiene y devuelve su ID."""
    clave = _clave_semestre(semestre)
    _validar_entero_positivo(id_diagnostico, "El identificador del diagnóstico")
    niveles = {
        "nivel_apoyo_hogar": nivel_apoyo_hogar,
        "nivel_socioeconomico": nivel_socioeconomico,
        "nivel_acceso_recursos": nivel_acceso_recursos,
    }
    for campo, valor in niveles.items():
        _validar_nivel_diagnostico(campo, valor)
    if consultar_diagnostico(base, id_matricula, semestre) is not None:
        raise ValueError(f"La matrícula {id_matricula} ya tiene un diagnóstico en {clave}.")
    if _existe_identificador_embebido(base, "diagnostico.id_diagnostico", id_diagnostico):
        raise ValueError(f"Ya existe un diagnóstico con identificador {id_diagnostico}.")

    ruta = f"semestres.{clave}.diagnostico"
    diagnostico = {"id_diagnostico": id_diagnostico, **niveles}
    # Solo se registra el diagnóstico si el espacio semestral sigue vacío.
    resultado = base.matriculas.update_one({"_id": id_matricula, ruta: None}, {"$set": {ruta: diagnostico}})
    if resultado.matched_count == 0:
        raise ValueError(f"No se pudo registrar el diagnóstico de la matrícula {id_matricula} en {clave}.")
    return id_diagnostico


def actualizar_diagnostico(base, id_matricula, semestre, *, nivel_apoyo_hogar=_SIN_CAMBIO,
                           nivel_socioeconomico=_SIN_CAMBIO, nivel_acceso_recursos=_SIN_CAMBIO):
    """Modifica los niveles de diagnóstico indicados y devuelve modified_count."""
    clave = _clave_semestre(semestre)
    ruta = f"semestres.{clave}.diagnostico"
    niveles = {
        "nivel_apoyo_hogar": nivel_apoyo_hogar,
        "nivel_socioeconomico": nivel_socioeconomico,
        "nivel_acceso_recursos": nivel_acceso_recursos,
    }
    cambios = {}
    for campo, valor in niveles.items():
        if valor is not _SIN_CAMBIO:
            _validar_nivel_diagnostico(campo, valor)
            cambios[f"{ruta}.{campo}"] = valor
    if not cambios:
        raise ValueError("Indica al menos un nivel para actualizar.")
    diagnostico = consultar_diagnostico(base, id_matricula, semestre)
    if diagnostico is None:
        raise ValueError(f"La matrícula {id_matricula} no tiene diagnóstico en {clave}.")

    filtro = {"_id": id_matricula, f"{ruta}.id_diagnostico": diagnostico["id_diagnostico"]}
    resultado = base.matriculas.update_one(filtro, {"$set": cambios})
    if resultado.matched_count == 0:
        raise ValueError(f"El diagnóstico de la matrícula {id_matricula} en {clave} cambió o ya no existe.")
    return resultado.modified_count


if __name__ == "__main__":
    if __package__:
        from .conexion import conectar
    else:
        from conexion import conectar

    cliente, base = conectar()
    with cliente:
        for escuela in listar_escuelas(base):
            print(escuela)
