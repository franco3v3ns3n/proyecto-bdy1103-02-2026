= 4. Manipulación de bases de datos no relacionales con operaciones CRUD

== 4.1 Implementación de las operaciones CRUD

Las operaciones CRUD corresponden a las cuatro acciones fundamentales para manipular información en una base de datos: creación (Create), lectura (Read), actualización (Update) y eliminación (Delete).

En el proyecto, estas operaciones se implementan mediante funciones de Python que utilizan los métodos proporcionados por PyMongo. Las funciones reciben la base de datos y los parámetros necesarios para realizar cada operación, incorporando validaciones de acuerdo con las necesidades del negocio.

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (0.8fr, 1.3fr, 1.6fr),
    align: (left, left, left),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Operación*], [*Métodos utilizados*], [*Aplicación en el proyecto*]),
    [Create], [`insert_one()`], [Registro de estudiantes, matrículas y recomendaciones.],
    [Read], [`find()`, `find_one()`, `count_documents()`], [Consulta de documentos y conteo de recomendaciones.],
    [Update], [`update_one()`], [Modificación de estudiantes, rendimientos y diagnósticos.],
    [Delete], [`delete_one()`], [Eliminación de estudiantes y recomendaciones.],
  )
]

La manipulación de documentos embebidos también se realiza mediante `update_one()`, utilizando operadores que permiten agregar, modificar o eliminar elementos dentro de un documento existente.

== 4.2 Creación de documentos (Create)

La creación permite incorporar nuevos documentos a las colecciones de la base de datos.

La función `crear_estudiante()` recibe los antecedentes personales del estudiante, comprueba la validez de sus datos y verifica que su identificador no se encuentre registrado.

Una vez realizadas las validaciones, se construye el documento y se inserta mediante el método `insert_one()`.

Fragmento de la función:

```python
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
```

El atributo `inserted_id` permite recuperar el identificador del documento incorporado. Si se intenta registrar un identificador duplicado, la operación genera un error.

La creación de matrículas utiliza el mismo método de inserción, incorporando adicionalmente validaciones sobre la existencia del estudiante, la escuela, el curso y la ausencia de otra matrícula para el mismo estudiante y año.

== 4.3 Lectura de documentos (Read)

Las operaciones de lectura permiten recuperar información almacenada sin modificar su contenido.

El método `find_one()` permite obtener un documento que coincida con un filtro determinado. En el proyecto se utiliza, entre otras operaciones, para buscar estudiantes y matrículas mediante su identificador.

```python
def buscar_estudiante(base, id_estudiante):
    _validar_entero_positivo(id_estudiante, "El identificador del estudiante")
    return base.estudiantes.find_one({"_id": id_estudiante})
```

Cuando se necesita recuperar múltiples documentos se utiliza `find()`. Por ejemplo, la siguiente función permite consultar las asignaturas de un curso determinado y ordenar los resultados por identificador:

```python
def listar_asignaturas(base, curso):
    _validar_curso(curso)
    return list(base.asignaturas.find({"curso": curso}).sort("_id"))
```

También se utiliza `count_documents()` para determinar la cantidad de documentos de una colección que coinciden con un filtro.

```python
def total_recomendaciones(base):
    return base.recomendaciones.count_documents({})
```

En este caso, el filtro vacío permite contar todas las recomendaciones almacenadas.

=== 4.3.1 Filtros y operadores de consulta

MongoDB proporciona operadores que permiten establecer condiciones sobre los documentos consultados.

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (0.65fr, 1.2fr, 2fr),
    align: (left, left, left),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Operador*], [*Función*], [*Aplicación*]),
    [`$lt`], [Menor que.], [Buscar matrículas con promedios inferiores a un valor.],
    [`$gte`], [Mayor o igual que.], [Buscar matrículas con promedios iguales o superiores a un valor.],
    [`$in`], [Coincidencia con algún valor de una lista.], [Consultar matrículas de determinados cursos.],
    [`$and`], [Cumplimiento simultáneo de condiciones.], [Consultar matrículas por escuela y año.],
    [`$or`], [Cumplimiento de al menos una condición.], [Identificar matrículas con bajo apoyo en el hogar o bajo nivel socioeconómico.],
    [`$ne`], [Distinto de.], [Evitar rendimientos duplicados por asignatura.],
    [`$exists`], [Existencia o ausencia de un campo.], [Identificar apoyos sociales sin referencia a una asignatura.],
  )
]

La siguiente función permite identificar las matrículas que presentan al menos un rendimiento inferior al promedio indicado durante un semestre:

```python
def buscar_matriculas_con_promedio_inferior(base, semestre, promedio=4.0):
    clave = _clave_semestre(semestre)
    _validar_promedio(promedio)
    filtro = {f"semestres.{clave}.rendimientos.promedio": {"$lt": promedio}}
    return _listar_matriculas(base, filtro)
```

La notación mediante puntos permite acceder a campos ubicados dentro de documentos embebidos y arreglos. En este ejemplo, MongoDB selecciona las matrículas que contienen al menos un promedio inferior al valor solicitado.

=== 4.3.2 Proyecciones

Las proyecciones permiten seleccionar los campos que deben incluirse o excluirse del resultado de una consulta.

En el proyecto se utiliza una proyección para recuperar los antecedentes principales de las matrículas sin incluir necesariamente todos sus rendimientos y diagnósticos.

```python
PROYECCION_MATRICULA = {
    "_id": 1,
    "id_estudiante": 1,
    "id_escuela": 1,
    "curso": 1,
    "anio": 1
}
```

Esta proyección se aplica mediante la siguiente función:

```python
def _listar_matriculas(base, filtro, orden="_id"):
    return list(base.matriculas.find(filtro, PROYECCION_MATRICULA).sort(orden))
```

De esta manera, las consultas recuperan únicamente los campos requeridos, evitando obtener antecedentes que no son necesarios para determinadas operaciones.

== 4.4 Actualización de documentos (Update)

Las operaciones de actualización permiten modificar información existente sin eliminar y volver a crear el documento completo.

El método `update_one()` recibe un filtro que identifica el documento y una expresión que establece los cambios que deben aplicarse.

En el proyecto, la función `actualizar_estudiante()` construye un diccionario con los campos que se desean modificar y utiliza el operador `$set` para actualizar únicamente dichos campos.

Fragmento de la función:

```python
resultado = base.estudiantes.update_one(
    {"_id": id_estudiante},
    {"$set": cambios}
)
if resultado.matched_count == 0:
    raise ValueError(f"El estudiante {id_estudiante} no existe.")
return resultado.modified_count
```

El atributo `matched_count` permite comprobar si se encontró el documento solicitado, mientras que `modified_count` indica la cantidad de documentos efectivamente modificados.

Este procedimiento permite actualizar los antecedentes de un estudiante sin alterar su identificador ni los campos que no requieren cambios.

== 4.5 Eliminación de documentos (Delete)

Las operaciones de eliminación permiten retirar documentos de una colección cuando dejan de ser necesarios.

En el sistema, la eliminación de estudiantes está condicionada a que no existan matrículas asociadas, con el propósito de evitar referencias hacia documentos inexistentes.

```python
def eliminar_estudiante(base, id_estudiante):
    if buscar_estudiante(base, id_estudiante) is None:
        raise ValueError(f"El estudiante {id_estudiante} no existe.")
    if base.matriculas.find_one({"id_estudiante": id_estudiante}, {"_id": 1}) is not None:
        raise ValueError(f"El estudiante {id_estudiante} tiene matrículas asociadas.")
    return base.estudiantes.delete_one({"_id": id_estudiante}).deleted_count
```

El método `delete_one()` elimina un documento que coincide con el filtro indicado. El atributo `deleted_count` permite conocer la cantidad de documentos eliminados.

Las recomendaciones educativas también pueden eliminarse cuando dejan de corresponder a los antecedentes del estudiante, aplicando previamente las validaciones de negocio correspondientes.

== 4.6 Manipulación de documentos embebidos y arreglos

Una característica del modelo implementado es que los rendimientos y diagnósticos se encuentran almacenados dentro de las matrículas.

Esto permite incorporar, actualizar y eliminar determinados antecedentes mediante operaciones sobre el documento principal.

=== 4.6.1 Incorporación de rendimientos mediante `$push`

La función `agregar_rendimiento()` permite incorporar un nuevo rendimiento académico al arreglo del semestre correspondiente.

Después de validar los antecedentes, se construye el documento del rendimiento y se utiliza el operador `$push`.

Fragmento de la función:

```python
rendimiento = {
    "id_rendimiento": id_rendimiento,
    "id_asignatura": id_asignatura,
    "promedio": float(promedio),
}
ruta = f"semestres.{clave}.rendimientos"
filtro = {"_id": id_matricula, f"{ruta}.id_asignatura": {"$ne": id_asignatura}}
resultado = base.matriculas.update_one(filtro, {"$push": {ruta: rendimiento}})
```

El operador `$push` agrega un elemento al arreglo existente. El filtro incorpora `$ne` para impedir que se registre más de un rendimiento correspondiente a la misma asignatura durante el semestre.

=== 4.6.2 Actualización de rendimientos mediante `$set`

La función `actualizar_promedio()` permite modificar el promedio de un rendimiento almacenado dentro de una matrícula.

Para ello, identifica la posición del rendimiento en el arreglo y construye la ruta del campo que debe modificarse.

Fragmento de la función:

```python
posicion = _posicion_rendimiento(base, id_matricula, semestre, id_rendimiento)
ruta = f"semestres.{clave}.rendimientos.{posicion}"
filtro = {"_id": id_matricula, f"{ruta}.id_rendimiento": id_rendimiento}
resultado = base.matriculas.update_one(
    filtro,
    {"$set": {f"{ruta}.promedio": float(promedio)}}
)
```

De esta forma, se modifica únicamente el promedio del rendimiento seleccionado, conservando sus demás atributos y los otros elementos del arreglo.

=== 4.6.3 Eliminación de rendimientos mediante `$pull`

La función `eliminar_rendimiento()` utiliza el operador `$pull` para retirar un rendimiento del arreglo correspondiente.

Fragmento de la función:

```python
ruta = f"semestres.{clave}.rendimientos"
filtro = {"_id": id_matricula, f"{ruta}.id_rendimiento": id_rendimiento}
resultado = base.matriculas.update_one(
    filtro,
    {"$pull": {ruta: {"id_rendimiento": id_rendimiento}}}
)
```

El operador `$pull` elimina los elementos del arreglo que cumplen la condición indicada. En este caso, se utiliza el identificador del rendimiento para seleccionar el elemento que debe retirarse.

La matrícula y los demás antecedentes permanecen almacenados.

=== 4.6.4 Registro y actualización de diagnósticos

Los diagnósticos se representan mediante un documento embebido dentro de cada semestre.

Cuando una matrícula todavía no posee un diagnóstico para el semestre indicado, la función `registrar_diagnostico()` utiliza `$set` para incorporar el documento correspondiente.

Posteriormente, la función `actualizar_diagnostico()` permite modificar uno o varios niveles del diagnóstico mediante rutas específicas hacia sus campos.

Estas operaciones permiten gestionar los antecedentes sociales sin reemplazar el documento completo de la matrícula.

== 4.7 Aplicación de las operaciones CRUD a las reglas de negocio

Las operaciones CRUD se utilizan conjuntamente para determinar, almacenar y mantener actualizadas las recomendaciones de apoyo educativo.

=== 4.7.1 Recomendaciones académicas

Las recomendaciones académicas se determinan a partir del promedio obtenido en cada asignatura durante un semestre.

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (1fr, 1.45fr),
    align: (left, left),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Promedio*], [*Apoyo recomendado*]),
    [Desde 1,0 hasta menos de 4,0], [Tutoría y material educativo.],
    [Desde 4,0 hasta menos de 5,0], [Material educativo.],
    [Desde 5,0 hasta 7,0], [No requiere apoyo académico.],
  )
]

La función `clasificar_promedio()` implementa estos criterios:

```python
def clasificar_promedio(promedio):
    crud._validar_promedio_academico(promedio)
    if promedio < 4:
        return ["TUTORIA", "MATERIAL_EDUCATIVO"]
    if promedio < 5:
        return ["MATERIAL_EDUCATIVO"]
    return []
```

La función `determinar_apoyos_academicos()` utiliza esta clasificación para consultar los apoyos disponibles en el catálogo, considerando la asignatura y el curso correspondiente.

=== 4.7.2 Recomendaciones sociales

Las recomendaciones sociales se determinan mediante los niveles registrados en el diagnóstico del estudiante.

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (1fr, 1.45fr),
    align: (left, left),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Condición*], [*Apoyo recomendado*]),
    [Nivel de apoyo en el hogar BAJO.], [Mentoría.],
    [Nivel socioeconómico BAJO y acceso a recursos BAJO.], [Apoyo tecnológico.],
  )
]

Ambas condiciones se evalúan de manera independiente, por lo que un estudiante puede requerir los dos tipos de apoyo simultáneamente.

Fragmento de la función `determinar_apoyos_sociales()`:

```python
tipos = []
if diagnostico["nivel_apoyo_hogar"] == "BAJO":
    tipos.append("MENTORIA")
if diagnostico["nivel_socioeconomico"] == "BAJO" and diagnostico["nivel_acceso_recursos"] == "BAJO":
    tipos.append("APOYO_TECNOLOGICO")
```

A diferencia de los apoyos académicos, las recomendaciones sociales no se encuentran asociadas a una asignatura específica.

=== 4.7.3 Generación y actualización de recomendaciones

La función `generar_recomendaciones()` procesa las matrículas correspondientes a un año y semestre determinados.

El procedimiento consiste en determinar los apoyos requeridos, consultar las recomendaciones almacenadas y comparar ambos conjuntos para identificar las operaciones necesarias.

```python
por_incorporar = sorted(esperadas - existentes)
por_eliminar = sorted(existentes - esperadas)
```

Las recomendaciones faltantes se incorporan mediante `insert_one()`, mientras que aquellas que dejan de corresponder se eliminan mediante `delete_one()`. Las recomendaciones que continúan siendo válidas permanecen almacenadas sin modificar sus identificadores.

Este mecanismo permite ejecutar nuevamente el procesamiento de un período sin generar recomendaciones duplicadas ni modificar los resultados de otros períodos.

Cuando se modifica un rendimiento académico o un diagnóstico, es necesario ejecutar nuevamente la generación de recomendaciones del período correspondiente.

=== 4.7.4 Consulta y resumen de recomendaciones

La función `resumen_recomendaciones()` permite obtener la cantidad de recomendaciones almacenadas para un año y semestre determinados, clasificándolas por escuela y tipo de apoyo.

Para ello, se consultan las matrículas, escuelas, apoyos educativos y recomendaciones correspondientes. Posteriormente, Python utiliza las referencias existentes entre los documentos para contabilizar los resultados.

Este procesamiento permite generar información resumida para identificar las necesidades de apoyo educativo de cada escuela.

== 4.8 Resultados de las pruebas

Se realizaron pruebas funcionales para comprobar las operaciones CRUD, los operadores de MongoDB, las reglas de negocio y las validaciones de integridad.

=== 4.8.1 Operaciones CRUD y consultas

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (1fr, 1.45fr),
    align: (left, left),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Operación evaluada*], [*Resultado*]),
    [Creación de estudiantes y matrículas.], [Documentos incorporados correctamente.],
    [Lectura mediante filtros y proyecciones.], [Resultados acordes con las condiciones solicitadas.],
    [Actualización de documentos.], [Campos modificados sin alterar los demás antecedentes.],
    [Eliminación de estudiantes sin matrículas.], [Documentos eliminados correctamente.],
    [Manipulación de documentos embebidos.], [Rendimientos y diagnósticos gestionados correctamente.],
    [Validaciones de integridad.], [19 operaciones inválidas rechazadas sin modificaciones parciales.],
  )
]

También se comprobó el funcionamiento de los operadores `$lt`, `$gte`, `$in`, `$and` y `$or`, además de los operadores de actualización `$set`, `$push` y `$pull`.

=== 4.8.2 Reglas de negocio

Se verificaron los valores límite de los promedios académicos y las condiciones que determinan los apoyos sociales.

En una prueba de reprocesamiento, se modificó el promedio de una asignatura de 3,99 a 4,0, obteniendo los siguientes resultados:

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (1.5fr, 1fr, 1fr, 1fr),
    align: (left, right, right, right),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Ejecución*], [*Incorporadas*], [*Eliminadas*], [*Conservadas*]),
    [Generación inicial.], [4], [0], [0],
    [Reprocesamiento.], [0], [1], [3],
    [Repetición sin cambios.], [0], [0], [3],
  )
]

La tutoría fue eliminada al dejar de corresponder, mientras que las recomendaciones restantes conservaron sus identificadores originales.

=== 4.8.3 Resultados generales

La aplicación de las reglas de negocio sobre los antecedentes originales produjo los siguientes resultados:

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (1fr, 0.9fr, 1.35fr, 0.9fr, 1.35fr, 0.7fr),
    align: (left, right, right, right, right, right),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Período*], [*Tutorías*], [*Materiales educativos*], [*Mentorías*], [*Apoyos tecnológicos*], [*Total*]),
    [2025-S1], [93], [299], [59], [21], [472],
    [2025-S2], [92], [292], [49], [17], [450],
    [2026-S1], [103], [297], [50], [17], [467],
    [2026-S2], [112], [290], [47], [14], [463],
    [*Total*], [*400*], [*1.178*], [*205*], [*69*], [*1.852*],
  )
]

Al repetir el procesamiento sin modificar los antecedentes, se conservaron las 1.852 recomendaciones sin generar duplicados ni alterar sus identificadores.

La ejecución completa de las pruebas finalizó con ocho grupos de comprobaciones exitosos y ninguno fallido.

== 4.9 Desafíos de implementación

Durante el desarrollo de las operaciones CRUD se identificaron los siguientes desafíos.

*Integridad referencial.* Las referencias entre documentos no disponen de las mismas restricciones automáticas que las claves foráneas del modelo relacional. Para abordar esta situación, se incorporaron validaciones mediante Python que comprueban la existencia y compatibilidad de las entidades relacionadas.

*Manipulación de estructuras anidadas.* La actualización de rendimientos y diagnósticos requiere identificar correctamente el semestre, el documento embebido y el campo que debe modificarse. Se utilizaron rutas mediante notación de puntos y los operadores `$set`, `$push` y `$pull` para realizar cambios específicos sin alterar otros antecedentes.

*Validación de tipos de datos.* Fue necesario considerar los tipos numéricos utilizados por Python y MongoDB para validar correctamente los identificadores y promedios académicos.

*Prevención de duplicados.* La incorporación de matrículas, rendimientos y recomendaciones requiere comprobar combinaciones de campos que deben permanecer únicas según las reglas del negocio.

*Actualización de recomendaciones.* El procesamiento debe identificar cuáles recomendaciones deben incorporarse, eliminarse o conservarse cuando cambian los antecedentes académicos o sociales.

*Consistencia durante el procesamiento.* La generación de recomendaciones realiza operaciones de escritura secuenciales. Se comprueban previamente los antecedentes del período, aunque un error durante las escrituras podría producir una actualización parcial. En ese caso, la solución permite volver a ejecutar el procesamiento una vez resuelto el problema.

Las soluciones adoptadas permiten cumplir los requerimientos del proyecto dentro de un entorno académico de uso local, sin incorporar mecanismos adicionales que excedan su alcance.
