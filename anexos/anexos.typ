#set page(paper: "a4", flipped: true)

#heading(numbering: none)[Anexo A — Modelo relacional]

#align(center)[
  #figure(
    image("../imagenes/modelo_relacional.png", width: 100%),
    caption: [Modelo relacional del proyecto],
  )
]

#set page(paper: "a4", flipped: false)

#heading(numbering: none)[Anexo B — Código completo del proyecto]

#show raw.where(block: true): set text(font: "DejaVu Sans Mono", size: 7pt)

#let incluir-script(nombre) = {
  heading(depth: 2, numbering: none, outlined: false)[#nombre]
  raw(read("../codigo/" + nombre), block: true, lang: "sql")
}

#incluir-script("BLOQUE_0_CREACION_TABLAS_E_INSERTS.sql")
#incluir-script("BLOQUE_1_RECORD_REPORTE_ESTUDIANTE.sql")
#incluir-script("BLOQUE_2_VARRAY_APOYOS_RECOMENDADOS.sql")
#incluir-script("BLOQUE_3_CURSOR_EXPLICITO_SIN_PARAMETROS.sql")
#incluir-script("BLOQUE_4_CURSOR_EXPLICITO_CON_PARAMETROS.sql")
#incluir-script("BLOQUE_5_CURSORES_Y_LOOPS_ANIDADOS.sql")
#incluir-script("BLOQUE_6_EXCEPCION_NO_DATA_FOUND.sql")
#incluir-script("BLOQUE_7_EXCEPCION_TOO_MANY_ROWS.sql")
#incluir-script("BLOQUE_8_EXCEPCION_USUARIO_CURSO_APOYO.sql")
#incluir-script("BLOQUE_9_FUNCION_DETERMINAR_APOYO_ACADEMICO.sql")
#incluir-script("BLOQUE_10_PROCEDIMIENTO_GENERAR_RECOMENDACIONES.sql")
#incluir-script("BLOQUE_11_PACKAGE_APOYOS_EDUCATIVOS.sql")
