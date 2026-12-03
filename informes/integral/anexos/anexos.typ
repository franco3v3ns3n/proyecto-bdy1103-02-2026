#let ep1 = (
  "BLOQUE_0_CREACION_TABLAS_E_INSERTS.sql",
  "BLOQUE_1_RECORD_REPORTE_ESTUDIANTE.sql",
  "BLOQUE_2_VARRAY_APOYOS_RECOMENDADOS.sql",
  "BLOQUE_3_CURSOR_EXPLICITO_SIN_PARAMETROS.sql",
  "BLOQUE_4_CURSOR_EXPLICITO_CON_PARAMETROS.sql",
  "BLOQUE_5_CURSORES_Y_LOOPS_ANIDADOS.sql",
  "BLOQUE_6_EXCEPCION_NO_DATA_FOUND.sql",
  "BLOQUE_7_EXCEPCION_TOO_MANY_ROWS.sql",
  "BLOQUE_8_EXCEPCION_USUARIO_CURSO_APOYO.sql",
  "BLOQUE_9_FUNCION_DETERMINAR_APOYO_ACADEMICO.sql",
  "BLOQUE_10_PROCEDIMIENTO_GENERAR_RECOMENDACIONES.sql",
  "BLOQUE_11_PACKAGE_APOYOS_EDUCATIVOS.sql",
)

#let ep2 = (
  "00_creacion_tablas_e_inserts.sql",
  "01_objetos_auxiliares.sql",
  "02_package_especificacion.sql",
  "03_package_cuerpo.sql",
  "04_trigger_validacion_fila.sql",
  "05_trigger_auditoria_sentencia.sql",
  "06_pruebas_y_demostraciones.sql",
)

#let solo-definiciones(fuente) = {
  let fuente = fuente.replace("\r\n", "\n")
  let inicio = "/* ============================================================\n   CREACION DE TABLAS\n   ============================================================ */"
  let fin = "/* ============================================================\n   INSERTS - ESCUELA"
  inicio + fuente.split(inicio).at(1).split(fin).first()
}

#let publicar-scripts(carpeta, archivos, lenguaje, ddl-inicial: false) = {
  for (i, nombre) in archivos.enumerate() {
    if i != 0 { pagebreak() }
    let fuente = read(carpeta + nombre)
    heading(level: 2, outlined: false, text(size: 11pt, nombre))
    if ddl-inicial and i == 0 { fuente = solo-definiciones(fuente) }
    raw(fuente, block: true, lang: lenguaje)
  }
}

#set page(flipped: true)
= Anexo A — Modelo relacional de EP1

#figure(
  image("/informes/ep1/imagenes/modelo_relacional.png", width: 100%),
  caption: [Esquema relacional de EP1],
)

#set page(flipped: false)
= Anexo B — Código fuente de EP1

Se muestran las definiciones de tablas y restricciones del bloque 0. Los registros de carga inicial se omiten debido a su extensión.

#publicar-scripts("/informes/ep1/codigo/", ep1, "sql", ddl-inicial: true)
#set page(flipped: true)
= Anexo C — Modelo relacional de EP2

#figure(
  image("/informes/ep2/imagenes/modelo_relacional.png", width: 100%),
  caption: [Esquema relacional de EP2, con las modificaciones de estudiantes y asignaciones de apoyo],
)

#set page(flipped: false)
= Anexo D — Código fuente de EP2

Se incluyen los siete scripts oficiales. Del primer script se muestran las definiciones de tablas y restricciones.

#publicar-scripts("/informes/ep2/scripts/", ep2, "sql", ddl-inicial: true)

#set page(flipped: true)
= Anexo E — Modelo documental de EP3 <anexo-modelo>

La matrícula agrupa los diagnósticos y rendimientos de `s1` y `s2`, que comparten la misma estructura.

#figure(
  image("/informes/ep3/imagenes/modelo_documental.svg", width: 91%),
  caption: [Modelo documental de la plataforma de apoyo educativo],
)

#block[
  #set text(size: 9.5pt)
  *Leyenda.* Las flechas azules apuntan a la colección cuyo `_id` se referencia. Los recuadros verdes indican documentos o arreglos embebidos. El asterisco marca campos que pueden omitirse.
]

#set page(flipped: false)
= Anexo F — Código fuente de EP3

#publicar-scripts("/mongodb/", ("crud.py", "recomendaciones.py", "conexion.py"), "python")
