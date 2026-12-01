from pymongo.errors import PyMongoError


if __package__:
    from . import crud
else:
    import crud


# Determinación de apoyos académicos y sociales

def clasificar_promedio(promedio):
    """Devuelve tutoría y material bajo 4, solo material bajo 5, o ningún apoyo desde 5."""
    crud._validar_promedio_academico(promedio)
    if promedio < 4:
        return ["TUTORIA", "MATERIAL_EDUCATIVO"]
    if promedio < 5:
        return ["MATERIAL_EDUCATIVO"]
    return []


def _buscar_ids_apoyos(base, filtro):
    """Recupera los IDs únicos de apoyos que cumplen el filtro, ordenados."""
    return sorted({apoyo["_id"] for apoyo in base.apoyos.find(filtro, {"_id": 1})})


def determinar_apoyos_academicos(base, id_matricula, semestre):
    """Calcula los IDs de tutorías y materiales según las notas y el curso de la matrícula."""
    rendimientos = crud.consultar_rendimientos(base, id_matricula, semestre)
    if not rendimientos:
        return []

    matricula = base.matriculas.find_one({"_id": id_matricula}, {"curso": 1})
    asignaturas_del_curso = {
        asignatura["_id"] for asignatura in crud.listar_asignaturas(base, matricula["curso"])
    }
    # Cada criterio vincula una asignatura con los tipos de apoyo que necesita.
    criterios = []
    for rendimiento in rendimientos:
        id_asignatura = rendimiento["id_asignatura"]
        if id_asignatura in asignaturas_del_curso:
            tipos = clasificar_promedio(rendimiento["promedio"])
            if tipos:
                criterios.append({"id_asignatura": id_asignatura, "tipo_apoyo": {"$in": tipos}})

    if not criterios:
        return []
    return _buscar_ids_apoyos(base, {"$or": criterios})


def determinar_apoyos_sociales(base, id_matricula, semestre):
    """Calcula mentoría y apoyo tecnológico según los niveles del diagnóstico semestral."""
    diagnostico = crud.consultar_diagnostico(base, id_matricula, semestre)
    if diagnostico is None:
        raise ValueError(f"La matrícula {id_matricula} no tiene diagnóstico en el semestre {semestre}.")

    # Las condiciones sociales son independientes: ambos apoyos pueden corresponder.
    tipos = []
    if diagnostico["nivel_apoyo_hogar"] == "BAJO":
        tipos.append("MENTORIA")
    if diagnostico["nivel_socioeconomico"] == "BAJO" and diagnostico["nivel_acceso_recursos"] == "BAJO":
        tipos.append("APOYO_TECNOLOGICO")

    if not tipos:
        return []
    return _buscar_ids_apoyos(base, {"tipo_apoyo": {"$in": tipos}, "id_asignatura": {"$exists": False}})


def determinar_recomendaciones(base, id_matricula, semestre):
    """Combina los IDs de apoyos académicos y sociales sin duplicados."""
    sociales = determinar_apoyos_sociales(base, id_matricula, semestre)
    academicos = determinar_apoyos_academicos(base, id_matricula, semestre)
    return sorted(set(sociales + academicos))


# Se reutilizan las consultas CRUD sin duplicar su implementación.
consultar_recomendaciones = crud.consultar_recomendaciones
total_recomendaciones = crud.total_recomendaciones
_TIPOS_APOYO = ("TUTORIA", "MATERIAL_EDUCATIVO", "MENTORIA", "APOYO_TECNOLOGICO")


# Validación y gestión individual de recomendaciones

def _validar_referencias(base, id_matricula, semestre, id_apoyo):
    """Valida semestre, matrícula, apoyo y compatibilidad del curso para apoyos académicos."""
    crud._clave_semestre(semestre)
    crud._validar_entero_positivo(id_apoyo, "El identificador del apoyo")
    matricula = crud.buscar_matricula(base, id_matricula)
    if matricula is None:
        raise ValueError(f"La matrícula {id_matricula} no existe.")
    apoyo = base.apoyos.find_one({"_id": id_apoyo})
    if apoyo is None:
        raise ValueError(f"El apoyo {id_apoyo} no existe.")
    if apoyo["tipo_apoyo"] in ("TUTORIA", "MATERIAL_EDUCATIVO"):
        asignatura = base.asignaturas.find_one({"_id": apoyo.get("id_asignatura")}, {"curso": 1})
        if asignatura is None or asignatura["curso"] != matricula["curso"]:
            raise ValueError(f"El apoyo {id_apoyo} no corresponde al curso de la matrícula {id_matricula}.")


def agregar_recomendacion(base, id_matricula, semestre, id_apoyo):
    """Inserta una recomendación justificada y no duplicada; devuelve su ObjectId."""
    _validar_referencias(base, id_matricula, semestre, id_apoyo)
    documento = {"id_matricula": id_matricula, "semestre": semestre, "id_apoyo": id_apoyo}
    if base.recomendaciones.find_one(documento, {"_id": 1}) is not None:
        raise ValueError("Ya existe una recomendación para esa matrícula, semestre y apoyo.")
    if id_apoyo not in determinar_recomendaciones(base, id_matricula, semestre):
        raise ValueError("El apoyo no corresponde a los antecedentes de la matrícula en ese semestre.")
    # PyMongo genera el ObjectId si el documento no incluye _id.
    return base.recomendaciones.insert_one(documento).inserted_id


def eliminar_recomendacion(base, id_matricula, semestre, id_apoyo):
    """Elimina una recomendación existente que ya no corresponde a los antecedentes."""
    _validar_referencias(base, id_matricula, semestre, id_apoyo)
    coincidencias = [doc for doc in consultar_recomendaciones(base, id_matricula, semestre)
                     if doc["id_apoyo"] == id_apoyo]
    if len(coincidencias) != 1:
        raise ValueError("Se esperaba una única recomendación para esa matrícula, semestre y apoyo.")
    if id_apoyo in determinar_recomendaciones(base, id_matricula, semestre):
        raise ValueError("El apoyo sigue correspondiendo a la matrícula en ese semestre.")
    resultado = base.recomendaciones.delete_one({"_id": coincidencias[0]["_id"]})
    if resultado.deleted_count != 1:
        raise ValueError("La recomendación ya no está almacenada.")
    return resultado.deleted_count


# Consultas por período y generación de recomendaciones

def _consultar_periodo(base, matriculas, semestre):
    """Recupera las recomendaciones de las matrículas y el semestre indicados."""
    filtro = {"id_matricula": {"$in": [m["_id"] for m in matriculas]}, "semestre": semestre}
    return list(base.recomendaciones.find(filtro).sort([("id_matricula", 1), ("id_apoyo", 1)]))


def listar_recomendaciones_periodo(base, anio, semestre):
    """Lista las recomendaciones almacenadas de un año y semestre."""
    crud._clave_semestre(semestre)
    return _consultar_periodo(base, crud.listar_matriculas(base, anio), semestre)


def generar_recomendaciones(base, anio, semestre):
    """Sincroniza los apoyos de un período y devuelve los recuentos de altas, bajas y conservados."""
    crud._clave_semestre(semestre)
    matriculas = crud.listar_matriculas(base, anio)
    if not matriculas:
        raise ValueError(f"No existen matrículas para el año {anio}.")

    # Todo el período debe tener un diagnóstico y apoyos calculables antes de escribir.
    esperadas = set()
    for matricula in matriculas:
        id_matricula = matricula["_id"]
        for id_apoyo in determinar_recomendaciones(base, id_matricula, semestre):
            esperadas.add((id_matricula, id_apoyo))

    almacenadas = _consultar_periodo(base, matriculas, semestre)
    existentes = {(doc["id_matricula"], doc["id_apoyo"]) for doc in almacenadas}
    if len(existentes) != len(almacenadas):
        raise ValueError("El período contiene recomendaciones duplicadas.")
    # Las diferencias de conjuntos indican qué insertar y qué retirar.
    # Las coincidencias se conservan sin escrituras ni cambios de ObjectId.
    por_incorporar = sorted(esperadas - existentes)
    por_eliminar = sorted(existentes - esperadas)
    # Valida todas las referencias afectadas antes de comenzar las escrituras.
    for id_matricula, id_apoyo in por_incorporar + por_eliminar:
        _validar_referencias(base, id_matricula, semestre, id_apoyo)

    # Las escrituras son secuenciales; un error puede dejar el período parcial.
    try:
        for id_matricula, id_apoyo in por_incorporar:
            agregar_recomendacion(base, id_matricula, semestre, id_apoyo)
        for id_matricula, id_apoyo in por_eliminar:
            eliminar_recomendacion(base, id_matricula, semestre, id_apoyo)
    except (PyMongoError, ValueError) as error:
        raise RuntimeError(f"El reprocesamiento de {anio}, semestre {semestre}, puede haber quedado parcial: {error}") from error

    return {
        "matriculas_procesadas": len(matriculas),
        "recomendaciones_incorporadas": len(por_incorporar),
        "recomendaciones_eliminadas": len(por_eliminar),
        "recomendaciones_conservadas": len(esperadas & existentes),
    }


# Resumen de resultados

def resumen_recomendaciones(base, anio, semestre):
    """Resume las recomendaciones almacenadas por escuela y tipo de apoyo en un período."""
    crud._clave_semestre(semestre)
    matriculas = crud.listar_matriculas(base, anio)
    # Los mapas por ID permiten relacionar los documentos en Python.
    escuelas_por_matricula = {m["_id"]: m["id_escuela"] for m in matriculas}
    tipos_por_apoyo = {apoyo["_id"]: apoyo["tipo_apoyo"] for apoyo in crud.listar_apoyos(base)}
    # Incluye todas las escuelas, aunque no tengan recomendaciones en el período.
    escuelas = {
        escuela["_id"]: {
            "id_escuela": escuela["_id"],
            "nombre": escuela["nombre"],
            "por_tipo": dict.fromkeys(_TIPOS_APOYO, 0),
            "total": 0,
        }
        for escuela in crud.listar_escuelas(base)
    }
    totales_por_tipo = dict.fromkeys(_TIPOS_APOYO, 0)
    almacenadas = _consultar_periodo(base, matriculas, semestre)
    for doc in almacenadas:
        id_escuela = escuelas_por_matricula[doc["id_matricula"]]
        tipo = tipos_por_apoyo.get(doc["id_apoyo"])
        if id_escuela not in escuelas or tipo not in totales_por_tipo:
            raise ValueError(f"La recomendación {doc['_id']} tiene una referencia de escuela o apoyo inválida.")
        escuelas[id_escuela]["por_tipo"][tipo] += 1
        escuelas[id_escuela]["total"] += 1
        totales_por_tipo[tipo] += 1

    return {
        "anio": anio,
        "semestre": semestre,
        "escuelas": list(escuelas.values()),
        "totales_por_tipo": totales_por_tipo,
        "total": len(almacenadas),
    }
