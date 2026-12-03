#set page(paper: "a4", flipped: true)

#heading(numbering: none)[Anexo A — Modelo relacional]

#align(center)[
  #figure(
    image("../imagenes/modelo_relacional.png", width: 100%),
    caption: [Modelo relacional del proyecto],
  )
]

#set page(paper: "a4", flipped: false)

#heading(numbering: none)[Anexo B — Código fuente del proyecto]

Los registros de carga inicial se omiten debido a su extensión. Del bloque 0 se incluyen las definiciones de tablas y sus restricciones.

#show raw.where(block: true): set text(font: "DejaVu Sans Mono", size: 8.5pt)

#let incluir-script(nombre) = {
  heading(depth: 2, numbering: none, outlined: false)[#nombre]
  raw(read("../codigo/" + nombre), block: true, lang: "sql")
}

#let incluir-creacion-tablas() = {
  let nombre = "BLOQUE_0_CREACION_TABLAS_E_INSERTS.sql"
  let fuente = read("../codigo/" + nombre).replace("\r\n", "\n")
  let inicio = "/* ============================================================\n   CREACION DE TABLAS\n   ============================================================ */"
  let fin = "/* ============================================================\n   INSERTS - ESCUELA"
  let definiciones = inicio + fuente.split(inicio).at(1).split(fin).at(0)
  heading(depth: 2, numbering: none, outlined: false)[#nombre — creación de tablas]
  raw(definiciones, block: true, lang: "sql")
}

#incluir-creacion-tablas()
#pagebreak()
#incluir-script("BLOQUE_1_RECORD_REPORTE_ESTUDIANTE.sql")
#pagebreak()
#incluir-script("BLOQUE_2_VARRAY_APOYOS_RECOMENDADOS.sql")
#pagebreak()
#incluir-script("BLOQUE_3_CURSOR_EXPLICITO_SIN_PARAMETROS.sql")
#pagebreak()
#incluir-script("BLOQUE_4_CURSOR_EXPLICITO_CON_PARAMETROS.sql")
#pagebreak()
#incluir-script("BLOQUE_5_CURSORES_Y_LOOPS_ANIDADOS.sql")
#pagebreak()
#incluir-script("BLOQUE_6_EXCEPCION_NO_DATA_FOUND.sql")
#pagebreak()
#incluir-script("BLOQUE_7_EXCEPCION_TOO_MANY_ROWS.sql")
#pagebreak()
#incluir-script("BLOQUE_8_EXCEPCION_USUARIO_CURSO_APOYO.sql")
#pagebreak()
#incluir-script("BLOQUE_9_FUNCION_DETERMINAR_APOYO_ACADEMICO.sql")
#pagebreak()
#incluir-script("BLOQUE_10_PROCEDIMIENTO_GENERAR_RECOMENDACIONES.sql")
#pagebreak()
#incluir-script("BLOQUE_11_PACKAGE_APOYOS_EDUCATIVOS.sql")
