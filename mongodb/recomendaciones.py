if __package__:
    from . import crud
else:
    import crud


def clasificar_promedio(promedio):
    crud._validar_promedio_academico(promedio)
    if promedio < 4:
        return ["TUTORIA", "MATERIAL_EDUCATIVO"]
    if promedio < 5:
        return ["MATERIAL_EDUCATIVO"]
    return []


def _buscar_ids_apoyos(base, filtro):
    return sorted({apoyo["_id"] for apoyo in base.apoyos.find(filtro, {"_id": 1})})


def determinar_apoyos_academicos(base, id_matricula, semestre):
    rendimientos = crud.consultar_rendimientos(base, id_matricula, semestre)
    if not rendimientos:
        return []

    matricula = base.matriculas.find_one({"_id": id_matricula}, {"curso": 1})
    asignaturas_del_curso = {
        asignatura["_id"] for asignatura in crud.listar_asignaturas(base, matricula["curso"])
    }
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
    diagnostico = crud.consultar_diagnostico(base, id_matricula, semestre)
    if diagnostico is None:
        raise ValueError(f"La matrícula {id_matricula} no tiene diagnóstico en el semestre {semestre}.")

    tipos = []
    if diagnostico["nivel_apoyo_hogar"] == "BAJO":
        tipos.append("MENTORIA")
    if diagnostico["nivel_socioeconomico"] == "BAJO" and diagnostico["nivel_acceso_recursos"] == "BAJO":
        tipos.append("APOYO_TECNOLOGICO")

    if not tipos:
        return []
    return _buscar_ids_apoyos(base, {"tipo_apoyo": {"$in": tipos}, "id_asignatura": {"$exists": False}})


def determinar_recomendaciones(base, id_matricula, semestre):
    sociales = determinar_apoyos_sociales(base, id_matricula, semestre)
    academicos = determinar_apoyos_academicos(base, id_matricula, semestre)
    return sorted(set(sociales + academicos))
