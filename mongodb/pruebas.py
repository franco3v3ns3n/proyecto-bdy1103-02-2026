import sys
import traceback
from collections import Counter
from datetime import datetime, timezone

# La demostración se puede ejecutar sin dejar cachés junto al código.
sys.dont_write_bytecode = True

from bson import ObjectId

import crud
import recomendaciones as rec
from conexion import conectar
from verificar_datos import ejecutar_verificacion


ANIO_PRUEBA = 2041
MARCA = "Temporal EP3 41-44"
ESTUDIANTE, SIN_MATRICULA, ESTUDIANTE_PENDIENTE = range(900440001, 900440004)
MATRICULA, MATRICULA_PENDIENTE, ID_LIBRE = range(900440011, 900440014)
RENDIMIENTO, RENDIMIENTO_ALTO = 900440021, 900440022
DIAGNOSTICO, DIAGNOSTICO_S2 = 900440031, 900440032
TIPOS = ("TUTORIA", "MATERIAL_EDUCATIVO", "MENTORIA", "APOYO_TECNOLOGICO")
PERIODOS = {
    (2025, 1): (93, 299, 59, 21, 472),
    (2025, 2): (92, 292, 49, 17, 450),
    (2026, 1): (103, 297, 50, 17, 467),
    (2026, 2): (112, 290, 47, 14, 463),
}


def preparar_pruebas(base):
    assert rec.total_recomendaciones(base) == 0, "Ya existen recomendaciones."
    assert not crud.listar_matriculas(base, ANIO_PRUEBA), "El año de prueba está ocupado."
    for id_estudiante in (ESTUDIANTE, SIN_MATRICULA, ESTUDIANTE_PENDIENTE):
        assert crud.buscar_estudiante(base, id_estudiante) is None, "ID de estudiante ocupado."
    for id_matricula in (MATRICULA, MATRICULA_PENDIENTE, ID_LIBRE):
        assert crud.buscar_matricula(base, id_matricula) is None, "ID de matrícula ocupado."
    for clave in ("s1", "s2"):
        assert base.matriculas.find_one({f"semestres.{clave}.rendimientos.id_rendimiento": {
            "$in": [RENDIMIENTO, RENDIMIENTO_ALTO, ID_LIBRE]
        }}) is None, "ID de rendimiento ocupado."
        assert base.matriculas.find_one({f"semestres.{clave}.diagnostico.id_diagnostico": {
            "$in": [DIAGNOSTICO, DIAGNOSTICO_S2, ID_LIBRE]
        }}) is None, "ID de diagnóstico ocupado."
    for nombre in ("asignaturas", "apoyos", "escuelas"):
        assert base[nombre].find_one({"_id": ID_LIBRE}) is None, f"ID libre ocupado en {nombre}."


def probar_crud(base, escuela, asignaturas):
    assert crud.crear_estudiante(base, ESTUDIANTE, "Inicial", MARCA, "2009-03-04") == ESTUDIANTE
    assert crud.crear_estudiante(base, SIN_MATRICULA, "Sin matrícula", MARCA) == SIN_MATRICULA
    assert crud.crear_matricula(base, MATRICULA, ESTUDIANTE, escuela, "1B", ANIO_PRUEBA) == MATRICULA
    assert crud.agregar_rendimiento(base, MATRICULA, 1, RENDIMIENTO, asignaturas[0], 3.5) == RENDIMIENTO
    assert crud.agregar_rendimiento(base, MATRICULA, 1, RENDIMIENTO_ALTO, asignaturas[1], 6) == RENDIMIENTO_ALTO
    assert crud.registrar_diagnostico(base, MATRICULA, 1, DIAGNOSTICO, "MEDIO", "MEDIO", "MEDIO") == DIAGNOSTICO
    estudiante = crud.buscar_estudiante(base, ESTUDIANTE)
    matricula = crud.buscar_matricula(base, MATRICULA)
    semestre = matricula["semestres"]["s1"]
    assert estudiante["nombres"] == "Inicial" and estudiante["_id"] == matricula["id_estudiante"]
    assert (matricula["id_escuela"], matricula["curso"], matricula["anio"]) == (escuela, "1B", ANIO_PRUEBA)
    assert crud.consultar_rendimientos(base, MATRICULA, 1) == semestre["rendimientos"]
    assert crud.consultar_diagnostico(base, MATRICULA, 1) == semestre["diagnostico"]
    assert crud.consultar_rendimientos(base, MATRICULA, 2) == []
    assert crud.consultar_diagnostico(base, MATRICULA, 2) is None
    print("Altas y lecturas de estudiante, matrícula, rendimientos y diagnóstico comprobadas.")

    assert crud.actualizar_estudiante(base, ESTUDIANTE, nombres="Actualizado", fecha_nacimiento="2008-02-29") == 1
    assert crud.buscar_estudiante(base, ESTUDIANTE) == {
        **estudiante, "nombres": "Actualizado", "fecha_nacimiento": datetime(2008, 2, 29, tzinfo=timezone.utc)
    }
    assert crud.actualizar_promedio(base, MATRICULA, 1, RENDIMIENTO, 3.99) == 1
    assert crud.actualizar_diagnostico(base, MATRICULA, 1, nivel_acceso_recursos="ALTO") == 1
    semestre["rendimientos"][0]["promedio"] = 3.99
    semestre["diagnostico"]["nivel_acceso_recursos"] = "ALTO"
    assert crud.buscar_matricula(base, MATRICULA) == matricula, "Cambió un campo ajeno a la actualización."
    assert crud.eliminar_rendimiento(base, MATRICULA, 1, RENDIMIENTO_ALTO) == 1
    assert crud.consultar_rendimientos(base, MATRICULA, 1) == semestre["rendimientos"][:1]
    assert crud.consultar_diagnostico(base, MATRICULA, 1) == semestre["diagnostico"]
    assert crud.agregar_rendimiento(base, MATRICULA, 1, RENDIMIENTO_ALTO, asignaturas[1], 6) == RENDIMIENTO_ALTO
    assert crud.buscar_matricula(base, MATRICULA) == matricula
    assert crud.eliminar_estudiante(base, SIN_MATRICULA) == 1
    assert crud.buscar_estudiante(base, SIN_MATRICULA) is None
    rechazar(crud.eliminar_estudiante, (base, ESTUDIANTE), "matrículas asociadas")
    assert crud.buscar_estudiante(base, ESTUDIANTE) is not None
    print("Actualizaciones puntuales y eliminaciones selectivas comprobadas; campos vecinos intactos.")


def rechazar(funcion, argumentos, mensaje):
    try:
        funcion(*argumentos)
    except ValueError as error:
        assert mensaje in str(error), f"{funcion.__name__}: {error}"
    else:
        raise AssertionError(f"{funcion.__name__} debía rechazar la operación.")


def probar_consultas(base, escuela):
    matriculas = list(base.matriculas.find())
    campos = ("_id", "id_estudiante", "id_escuela", "curso", "anio")
    casos = [
        ("$lt", crud.buscar_matriculas_con_promedio_inferior(base, 1),
         [m for m in matriculas if any(r["promedio"] < 4 for r in m["semestres"]["s1"]["rendimientos"])]),
        ("$gte", crud.buscar_matriculas_con_promedio_minimo(base, 1, 4),
         [m for m in matriculas if any(r["promedio"] >= 4 for r in m["semestres"]["s1"]["rendimientos"])]),
        ("$in", crud.buscar_matriculas_por_cursos(base, ["1B", "4M"]),
         [m for m in matriculas if m["curso"] in ("1B", "4M")]),
        ("$and", crud.buscar_matriculas_por_escuela_y_anio(base, escuela, ANIO_PRUEBA),
         [m for m in matriculas if m["id_escuela"] == escuela and m["anio"] == ANIO_PRUEBA]),
        ("$or", crud.buscar_matriculas_con_nivel_socioeconomico_o_apoyo_bajo(base, 1),
         [m for m in matriculas if (d := m["semestres"]["s1"]["diagnostico"]) is not None
          and (d["nivel_socioeconomico"] == "BAJO" or d["nivel_apoyo_hogar"] == "BAJO")]),
    ]
    for operador, resultado, esperadas in casos:
        proyectadas = [{campo: m[campo] for campo in campos} for m in sorted(esperadas, key=lambda m: m["_id"])]
        assert resultado == proyectadas and resultado, f"Resultado o proyección incorrectos con {operador}."
        print(f"{operador}: {len(resultado)} matrículas con la proyección prevista.")
    assert MATRICULA in {m["_id"] for m in casos[0][1]}
    completos = crud.consultar_rendimientos(base, MATRICULA, 1)
    filtrados = crud.consultar_rendimientos_inferiores(base, MATRICULA, 1)
    assert [d["id_rendimiento"] for d in completos] == [RENDIMIENTO, RENDIMIENTO_ALTO]
    assert filtrados == completos[:1] and filtrados[0]["promedio"] < 4 <= completos[1]["promedio"]
    print("La matrícula coincide por una nota; el arreglo filtrado devuelve solo ese rendimiento.")


def documentos_periodo(base, anio, semestre):
    documentos = rec.listar_recomendaciones_periodo(base, anio, semestre)
    assert all(set(d) == {"_id", "id_matricula", "semestre", "id_apoyo"} and isinstance(d["_id"], ObjectId)
               and d["semestre"] == semestre for d in documentos), "Estructura de recomendación incorrecta."
    pares = {(d["id_matricula"], d["id_apoyo"]): d["_id"] for d in documentos}
    assert len(pares) == len(documentos), "El período contiene recomendaciones duplicadas."
    return pares


def generar_y_registrar(base, anio, semestre, registro):
    periodo = (anio, semestre)
    if periodo not in registro:
        ids_anteriores = {d["_id"] for d in rec.listar_recomendaciones_periodo(base, *periodo)}
        registro[periodo] = {"anteriores": ids_anteriores, "creados": set()}
    lote = registro[periodo]
    try:
        return rec.generar_recomendaciones(base, *periodo)
    finally:
        ids = {d["_id"] for d in rec.listar_recomendaciones_periodo(base, *periodo)}
        lote["creados"].update(ids - lote["anteriores"])


def resultado_generacion(matriculas, altas, bajas, conservadas):
    return {"matriculas_procesadas": matriculas, "recomendaciones_incorporadas": altas,
            "recomendaciones_eliminadas": bajas, "recomendaciones_conservadas": conservadas}


def comprobar_resumen(base, anio, semestre):
    matriculas = {m["_id"]: m["id_escuela"] for m in crud.listar_matriculas(base, anio)}
    apoyos = {a["_id"]: a["tipo_apoyo"] for a in crud.listar_apoyos(base)}
    escuelas = [(e["_id"], e["nombre"]) for e in crud.listar_escuelas(base)]
    pares = documentos_periodo(base, anio, semestre)
    cantidades = Counter((matriculas[m], apoyos[a]) for m, a in pares)
    resumen = rec.resumen_recomendaciones(base, anio, semestre)
    assert [(e["id_escuela"], e["nombre"]) for e in resumen["escuelas"]] == escuelas
    for fila in resumen["escuelas"]:
        esperadas = {tipo: cantidades[fila["id_escuela"], tipo] for tipo in TIPOS}
        assert fila["por_tipo"] == esperadas and fila["total"] == sum(esperadas.values())
    assert resumen["totales_por_tipo"] == {t: sum(cantidades[e, t] for e, _ in escuelas) for t in TIPOS}
    assert resumen["total"] == len(pares)
    return resumen


def probar_periodos_originales(base, registro):
    capturas = {}
    for (anio, semestre), esperado in PERIODOS.items():
        assert comprobar_resumen(base, anio, semestre)["total"] == 0
        cantidad_matriculas = 175 if anio == 2025 else 176
        assert generar_y_registrar(base, anio, semestre, registro) == resultado_generacion(
            cantidad_matriculas, esperado[-1], 0, 0
        )
        capturas[anio, semestre] = documentos_periodo(base, anio, semestre)
        resumen = comprobar_resumen(base, anio, semestre)
        valores = tuple(resumen["totales_por_tipo"][t] for t in TIPOS) + (resumen["total"],)
        assert valores == esperado, f"{anio}-S{semestre}: {valores} difiere de {esperado}."
        print(f"{anio}-S{semestre}: {dict(zip(TIPOS, valores))}, total {valores[-1]}.")

    assert sum(len(pares) for pares in capturas.values()) == rec.total_recomendaciones(base) == 1852
    for (anio, semestre), captura in capturas.items():
        assert generar_y_registrar(base, anio, semestre, registro) == resultado_generacion(
            175 if anio == 2025 else 176, 0, 0, len(captura)
        )
        assert documentos_periodo(base, anio, semestre) == captura
        print(f"Idempotencia {anio}-S{semestre}: 0 altas, 0 bajas y {len(captura)} ObjectId conservados.")


def probar_reglas_y_reprocesamiento(base, registro, asignatura):
    tutor, material, mentoria, tecnologico = TIPOS
    fronteras = [(1, [tutor, material]), (3.99, [tutor, material]), (4, [material]),
                (4.99, [material]), (5, []), (7, [])]
    for promedio, esperado in fronteras:
        assert rec.clasificar_promedio(promedio) == esperado, f"Clasificación incorrecta para {promedio}."
    print("Clasificación comprobada en los seis promedios límite.")

    apoyos = {}
    for apoyo in crud.listar_apoyos(base):
        if apoyo.get("id_asignatura") == asignatura or "id_asignatura" not in apoyo:
            apoyos[apoyo["tipo_apoyo"]] = apoyo["_id"]
    t, m, h, a = (apoyos[tipo] for tipo in TIPOS)
    antes_originales = {p: documentos_periodo(base, *p) for p in PERIODOS}
    assert crud.registrar_diagnostico(base, MATRICULA, 2, DIAGNOSTICO_S2, "BAJO", "BAJO", "BAJO") == DIAGNOSTICO_S2
    assert generar_y_registrar(base, ANIO_PRUEBA, 2, registro) == resultado_generacion(1, 2, 0, 0)
    segundo_semestre = documentos_periodo(base, ANIO_PRUEBA, 2)
    assert set(segundo_semestre) == {(MATRICULA, h), (MATRICULA, a)}

    material_original = None
    for promedio, cambio, tipos_esperados in (
        (3.99, (2, 0, 0), {t, m}), (4, (0, 1, 1), {m}), (4.99, (0, 0, 1), {m}),
        (5, (0, 1, 0), set()), (3.99, (2, 0, 0), {t, m}),
    ):
        antes = documentos_periodo(base, ANIO_PRUEBA, 1)
        crud.actualizar_promedio(base, MATRICULA, 1, RENDIMIENTO, promedio)
        assert documentos_periodo(base, ANIO_PRUEBA, 1) == antes, "Se generaron recomendaciones automáticamente."
        assert comprobar_resumen(base, ANIO_PRUEBA, 1)["total"] == len(antes)
        assert generar_y_registrar(base, ANIO_PRUEBA, 1, registro) == resultado_generacion(1, *cambio)
        despues = documentos_periodo(base, ANIO_PRUEBA, 1)
        assert set(despues) == {(MATRICULA, id_apoyo) for id_apoyo in tipos_esperados}
        if material_original is None:
            material_original = despues[MATRICULA, m]
        elif promedio in (4, 4.99):
            assert despues[MATRICULA, m] == material_original
        elif promedio == 3.99:
            assert despues[MATRICULA, m] != material_original
    print("Transición académica completa: altas, bajas y ObjectId del material verificados.")

    academicos = documentos_periodo(base, ANIO_PRUEBA, 1)
    for cambios, movimiento, sociales in (
        ({"nivel_apoyo_hogar": "BAJO"}, (1, 0, 2), {h}),
        ({"nivel_socioeconomico": "BAJO"}, (0, 0, 3), {h}),
        ({"nivel_acceso_recursos": "BAJO"}, (1, 0, 3), {h, a}),
        ({"nivel_apoyo_hogar": "MEDIO"}, (0, 1, 3), {a}),
        ({"nivel_socioeconomico": "MEDIO"}, (0, 1, 2), set()),
    ):
        antes = documentos_periodo(base, ANIO_PRUEBA, 1)
        assert crud.actualizar_diagnostico(base, MATRICULA, 1, **cambios) == 1
        assert documentos_periodo(base, ANIO_PRUEBA, 1) == antes
        assert set(rec.determinar_apoyos_sociales(base, MATRICULA, 1)) == sociales
        assert generar_y_registrar(base, ANIO_PRUEBA, 1, registro) == resultado_generacion(1, *movimiento)
        despues = documentos_periodo(base, ANIO_PRUEBA, 1)
        assert set(despues) == academicos.keys() | {(MATRICULA, id_apoyo) for id_apoyo in sociales}
        assert all(despues[par] == oid for par, oid in academicos.items())
    assert documentos_periodo(base, ANIO_PRUEBA, 2) == segundo_semestre
    assert all(documentos_periodo(base, *p) == ids for p, ids in antes_originales.items())
    print("Mentoría y tecnología verificadas juntas y por separado; ObjectId académicos y otros períodos intactos.")


def estado_pruebas(base):
    return (list(base.estudiantes.find({"_id": {"$in": [ESTUDIANTE, SIN_MATRICULA, ESTUDIANTE_PENDIENTE]}}).sort("_id")),
            crud.buscar_matricula(base, MATRICULA), crud.buscar_matricula(base, MATRICULA_PENDIENTE),
            list(base.recomendaciones.find().sort("_id")))


def probar_integridad(base, escuela, asignatura):
    tutor = next(a["_id"] for a in crud.listar_apoyos(base)
                 if a.get("id_asignatura") == asignatura and a["tipo_apoyo"] == "TUTORIA")
    mentoria = next(a["_id"] for a in crud.listar_apoyos(base) if a["tipo_apoyo"] == "MENTORIA")
    incompatible = crud.listar_asignaturas(base, "2B")[0]["_id"]
    antes = estado_pruebas(base)
    casos = [
        (crud.crear_estudiante, (ESTUDIANTE, "Otro", MARCA), "Ya existe"),
        (crud.crear_matricula, (MATRICULA, ESTUDIANTE, escuela, "1B", ANIO_PRUEBA), "identificador"),
        (crud.crear_matricula, (ID_LIBRE, ESTUDIANTE, escuela, "1B", ANIO_PRUEBA), "ya tiene una matrícula"),
        (crud.crear_matricula, (ID_LIBRE, SIN_MATRICULA, escuela, "1B", ANIO_PRUEBA), "estudiante"),
        (crud.crear_matricula, (ID_LIBRE, ESTUDIANTE, ID_LIBRE, "1B", ANIO_PRUEBA), "escuela"),
        (crud.crear_matricula, (ID_LIBRE, ESTUDIANTE, escuela, "9B", ANIO_PRUEBA), "no es válido"),
        (crud.agregar_rendimiento, (MATRICULA, 3, ID_LIBRE, asignatura, 4), "semestre"),
        (crud.agregar_rendimiento, (MATRICULA, 1, ID_LIBRE, incompatible, 4), "no corresponde"),
        (crud.agregar_rendimiento, (MATRICULA, 2, RENDIMIENTO, asignatura, 4), "Ya existe un rendimiento"),
        (crud.agregar_rendimiento, (MATRICULA, 1, ID_LIBRE, asignatura, 4), "ya tiene un rendimiento"),
        (crud.actualizar_promedio, (MATRICULA, 1, RENDIMIENTO, 7.1), "entre 1 y 7"),
        (crud.registrar_diagnostico, (MATRICULA, 1, ID_LIBRE, "BAJO", "MEDIO", "ALTO"), "ya tiene un diagnóstico"),
        (crud.registrar_diagnostico, (MATRICULA, 1, ID_LIBRE, "otro", "MEDIO", "ALTO"), "BAJO, MEDIO o ALTO"),
        (rec.agregar_recomendacion, (MATRICULA, 1, tutor), "Ya existe"),
        (rec.agregar_recomendacion, (MATRICULA, 1, ID_LIBRE), "El apoyo"),
        (rec.agregar_recomendacion, (ID_LIBRE, 1, tutor), "La matrícula"),
        (rec.agregar_recomendacion, (MATRICULA, 1, mentoria), "no corresponde a los antecedentes"),
        (rec.eliminar_recomendacion, (MATRICULA, 1, tutor), "sigue correspondiendo"),
        (rec.generar_recomendaciones, (ANIO_PRUEBA, 0), "semestre"),
    ]
    for funcion, argumentos, mensaje in casos:
        rechazar(funcion, (base, *argumentos), mensaje)
        assert estado_pruebas(base) == antes, f"{funcion.__name__} dejó cambios parciales."
    print(f"{len(casos)} operaciones inválidas rechazadas, sin modificaciones parciales.")

    crud.crear_estudiante(base, ESTUDIANTE_PENDIENTE, "Pendiente", MARCA)
    crud.crear_matricula(base, MATRICULA_PENDIENTE, ESTUDIANTE_PENDIENTE, escuela, "1B", ANIO_PRUEBA)
    assert crud.actualizar_promedio(base, MATRICULA, 1, RENDIMIENTO, 5) == 1
    antes = estado_pruebas(base)
    rechazar(rec.generar_recomendaciones, (base, ANIO_PRUEBA, 1), "no tiene diagnóstico")
    assert estado_pruebas(base) == antes, "Se modificó un período con un diagnóstico pendiente."

    matriculas = {d["_id"] for d in base.matriculas.find({}, {"_id": 1})}
    apoyos = {d["_id"] for d in base.apoyos.find({}, {"_id": 1})}
    combinaciones = set()
    for doc in base.recomendaciones.find():
        clave = doc["id_matricula"], doc["semestre"], doc["id_apoyo"]
        assert clave[0] in matriculas and clave[1] in (1, 2) and clave[2] in apoyos
        assert clave not in combinaciones, "Recomendación duplicada."
        combinaciones.add(clave)
    print(f"Diagnóstico pendiente bloqueó la generación; {len(combinaciones)} recomendaciones con referencias válidas.")


def limpiar_pruebas(base, registro):
    ids_matriculas = [MATRICULA, MATRICULA_PENDIENTE, ID_LIBRE]
    ids_creados = {d["_id"] for d in base.recomendaciones.find(
        {"id_matricula": {"$in": ids_matriculas}}, {"_id": 1}
    )}
    for periodo, lote in registro.items():
        ids = {d["_id"] for d in rec.listar_recomendaciones_periodo(base, *periodo)}
        ids_creados.update((ids - lote["anteriores"]) | lote["creados"])
    cantidad = 0
    if ids_creados:
        assert all(isinstance(oid, ObjectId) for oid in ids_creados)
        cantidad = base.recomendaciones.delete_many({"_id": {"$in": list(ids_creados)}}).deleted_count
    supervivientes = base.recomendaciones.count_documents({"id_matricula": {"$in": ids_matriculas}})
    assert supervivientes == 0, "Todavía hay recomendaciones asociadas a las matrículas temporales."

    matriculas = 0
    for id_matricula, id_estudiante in ((MATRICULA, ESTUDIANTE), (MATRICULA_PENDIENTE, ESTUDIANTE_PENDIENTE)):
        matriculas += base.matriculas.delete_one({
            "_id": id_matricula, "id_estudiante": id_estudiante, "anio": ANIO_PRUEBA
        }).deleted_count
    matriculas += base.matriculas.delete_one({
        "_id": ID_LIBRE, "id_estudiante": {"$in": [ESTUDIANTE, SIN_MATRICULA]}, "anio": ANIO_PRUEBA
    }).deleted_count
    estudiantes = 0
    for id_estudiante in (ESTUDIANTE, SIN_MATRICULA, ESTUDIANTE_PENDIENTE):
        assert base.matriculas.find_one({"id_estudiante": id_estudiante}) is None
        estudiantes += base.estudiantes.delete_one({"_id": id_estudiante, "apellidos": MARCA}).deleted_count
    assert rec.total_recomendaciones(base) == 0, "La colección de recomendaciones no quedó vacía."
    print(f"Limpieza final: {cantidad} recomendaciones por ObjectId, {matriculas} matrículas y {estudiantes} estudiantes.")


def ejecutar_pruebas():
    exitosas = fallidas = 0
    try:
        print("== Verificación inicial ==")
        ejecutar_verificacion()
        cliente, base = conectar()
        with cliente:
            preparar_pruebas(base)
            exitosas += 1
            escuela = crud.listar_escuelas(base)[0]["_id"]
            asignaturas = [a["_id"] for a in crud.listar_asignaturas(base, "1B")]
            registro = {}
            grupos = [
                ("CRUD", probar_crud, (escuela, asignaturas)),
                ("Operadores y proyecciones", probar_consultas, (escuela,)),
                ("Períodos originales y resúmenes", probar_periodos_originales, (registro,)),
                ("Reglas y reprocesamiento", probar_reglas_y_reprocesamiento, (registro, asignaturas[0])),
                ("Integridad y rechazos", probar_integridad, (escuela, asignaturas[0])),
            ]
            try:
                for nombre, prueba, argumentos in grupos:
                    print(f"\n== {nombre} ==")
                    prueba(base, *argumentos)
                    exitosas += 1
                    print(f"OK: {nombre}.")
            finally:
                print("\n== Limpieza ==")
                try:
                    limpiar_pruebas(base, registro)
                    exitosas += 1
                finally:
                    print("\n== Verificación final ==")
                    ejecutar_verificacion()
                    exitosas += 1
    except Exception as error:
        fallidas += 1
        print(f"FALLO: {type(error).__name__}: {error}", file=sys.stderr)
        traceback.print_exc()
    print(f"\nComprobaciones por grupo: {exitosas} exitosas, {fallidas} fallidas.")
    return 1 if fallidas else 0


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Ejecuta las pruebas sin optimización para habilitar las instrucciones assert.")
    raise SystemExit(ejecutar_pruebas())
