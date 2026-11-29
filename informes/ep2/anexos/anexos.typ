// Este archivo corresponde a anexos/anexos.typ.
// Imagen pendiente: imagenes/modelo_relacional.png
// Se lee solo la seccion de creacion de tablas del script 00 original; no se crea otro SQL.

#import "../estilos/estilos.typ": codigo-anexo

#set page(paper: "a4", flipped: true)

#heading(numbering: none)[Anexo A — Modelo relacional]

El siguiente diagrama presenta la estructura relacional de la base de datos utilizada en el proyecto, incluyendo sus tablas y relaciones.

#figure(
  image("../imagenes/modelo_relacional.png", width: 100%),
  caption: [Modelo relacional de la base de datos],
)

#pagebreak()
#set page(paper: "a4", flipped: false)

#heading(numbering: none)[Anexo B — Código fuente del proyecto]

Este anexo presenta los scripts SQL y PL/SQL utilizados para implementar las funciones, procedimientos, packages y triggers de la plataforma de apoyo educativo.

Se incluye la definición de las tablas y restricciones de la base de datos, junto con los objetos auxiliares, las unidades almacenadas y las pruebas de funcionamiento.

Los registros de carga inicial del archivo `00_creacion_tablas_e_inserts.sql` se omiten del informe debido a su extensión. Esta omisión no modifica el archivo original ni los datos utilizados en el desarrollo y las pruebas del proyecto.

Los scripts se presentan en el siguiente orden:

+ `00_creacion_tablas_e_inserts.sql`: únicamente el fragmento de creación de tablas y restricciones; se excluyen las operaciones de eliminación y carga de datos.
+ `01_objetos_auxiliares.sql`: tabla de auditoría y secuencias.
+ `02_package_especificacion.sql`: especificación pública del package.
+ `03_package_cuerpo.sql`: implementación de funciones y procedimientos.
+ `04_trigger_validacion_fila.sql`: validación de asignaciones por fila.
+ `05_trigger_auditoria_sentencia.sql`: registro de operaciones por sentencia.
+ `06_pruebas_y_demostraciones.sql`: comprobaciones de funcionamiento de los objetos implementados.

#show raw.where(block: true): codigo-anexo

#let incluir-script(nombre) = {
  heading(depth: 2, numbering: none, outlined: false)[#nombre]
  raw(read("../scripts/" + nombre), block: true, lang: "sql")
}

// Se delimita el bloque DDL del script original mediante encabezados existentes.
// Normalizar CRLF permite reconocer los delimitadores en distintos sistemas.
#let incluir-creacion-tablas() = {
  let nombre = "00_creacion_tablas_e_inserts.sql"
  let fuente = read("../scripts/" + nombre).replace("\r\n", "\n")
  let inicio = "/* ============================================================\n   CREACION DE TABLAS\n   ============================================================ */"
  let fin = "/* ============================================================\n   INSERTS - ESCUELA"
  let definiciones = inicio + fuente.split(inicio).at(1).split(fin).at(0)
  heading(depth: 2, numbering: none, outlined: false)[#nombre — creación de tablas]
  raw(definiciones, block: true, lang: "sql")
}

#incluir-creacion-tablas()
#pagebreak()
#incluir-script("01_objetos_auxiliares.sql")
#pagebreak()
#incluir-script("02_package_especificacion.sql")
#pagebreak()
#incluir-script("03_package_cuerpo.sql")
#pagebreak()
#incluir-script("04_trigger_validacion_fila.sql")
#pagebreak()
#incluir-script("05_trigger_auditoria_sentencia.sql")
#pagebreak()
#incluir-script("06_pruebas_y_demostraciones.sql")
