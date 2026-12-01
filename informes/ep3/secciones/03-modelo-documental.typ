= Elaboración del modelo de datos no relacional

== Tipos de modelos de datos no relacionales

Las bases de datos no relacionales presentan diferentes modelos de organización de la información. Cada uno posee características que permiten responder a distintas necesidades de almacenamiento y consulta.

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (1fr, 2fr, 1fr),
    align: (left, left, left),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Modelo*], [*Características*], [*Ejemplo de gestor*]),
    [Clave-valor], [Almacena valores asociados a claves únicas que permiten recuperar directamente la información.], [Redis],
    [Documental], [Organiza la información mediante documentos que pueden contener campos, arreglos y estructuras anidadas.], [MongoDB],
    [Familias de columnas], [Organiza los datos mediante familias de columnas y permite distribuir grandes volúmenes de información.], [Apache Cassandra],
    [Grafos], [Representa entidades mediante nodos y sus relaciones mediante aristas.], [Neo4j],
  )
]

La elección de un modelo depende de la naturaleza de los datos, las relaciones entre ellos y las operaciones que deben realizarse sobre la información.

== Selección y justificación del modelo documental

Para el sistema de apoyo educativo se seleccionó el modelo documental, implementado mediante MongoDB.

El principal fundamento de esta elección es que los antecedentes académicos y sociales utilizados para generar recomendaciones pertenecen a una matrícula y a un período académico determinados. Por lo tanto, resulta conveniente almacenar esta información de forma conjunta.

El modelo documental permite:

- Agrupar los rendimientos y diagnósticos dentro de cada matrícula.
- Organizar los antecedentes mediante documentos embebidos y arreglos.
- Recuperar conjuntamente la información necesaria para generar recomendaciones.
- Adaptar la estructura de los documentos según el tipo de apoyo educativo.
- Mantener referencias hacia información compartida, evitando duplicaciones innecesarias.

La solución combina documentos embebidos y referencias entre colecciones para aprovechar las ventajas de ambas alternativas.

== Estructura de la base de datos

La base de datos `apoyo_educativo_ep3` está organizada en seis colecciones.

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (1.15fr, 2fr, 0.85fr),
    align: (left, left, right),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Colección*], [*Descripción*], [*Documentos iniciales*]),
    [`escuelas`], [Información de las escuelas participantes.], [3],
    [`estudiantes`], [Antecedentes personales de los estudiantes.], [195],
    [`asignaturas`], [Asignaturas correspondientes a los distintos cursos.], [36],
    [`apoyos`], [Catálogo de apoyos educativos disponibles.], [74],
    [`matriculas`], [Matrículas y antecedentes académicos y sociales de cada estudiante por año.], [351],
    [`recomendaciones`], [Apoyos educativos recomendados para cada matrícula y semestre.], [0],
  )
]

La información inicial comprende 659 documentos principales. Dentro de las matrículas se encuentran almacenados 2.106 rendimientos académicos y 702 diagnósticos semestrales.

La colección de recomendaciones se encuentra inicialmente vacía, debido a que su contenido se obtiene mediante la ejecución de las reglas de negocio.

== Documentos embebidos

Los documentos embebidos permiten almacenar información relacionada dentro de un documento principal.

En el sistema desarrollado, cada matrícula contiene un documento denominado `semestres`, compuesto por dos documentos correspondientes al primer y segundo semestre del año académico.

Cada semestre contiene un diagnóstico y un arreglo de rendimientos académicos.

La siguiente estructura corresponde a un fragmento de un documento de la colección `matriculas`, en el cual se muestra el primer semestre:

```json
{
  "_id": 20001,
  "id_estudiante": 10167,
  "id_escuela": 1,
  "curso": "1B",
  "anio": 2025,
  "semestres": {
    "s1": {
      "diagnostico": {
        "id_diagnostico": 50001,
        "nivel_apoyo_hogar": "MEDIO",
        "nivel_socioeconomico": "ALTO",
        "nivel_acceso_recursos": "ALTO"
      },
      "rendimientos": [
        {
          "id_rendimiento": 40001,
          "id_asignatura": 30001,
          "promedio": 5.4
        },
        {
          "id_rendimiento": 40002,
          "id_asignatura": 30002,
          "promedio": 6.1
        },
        {
          "id_rendimiento": 40003,
          "id_asignatura": 30003,
          "promedio": 6.1
        }
      ]
    }
  }
}
```

Esta organización permite consultar los antecedentes académicos y sociales de una matrícula sin acceder a colecciones independientes de rendimientos y diagnósticos.

Además, al existir una estructura semestral definida, es posible acceder directamente al período requerido y manipular sus documentos y arreglos mediante los operadores de MongoDB.

== Referencias entre colecciones

Las referencias permiten establecer relaciones entre documentos mediante sus identificadores.

En el modelo implementado se utilizan referencias cuando la información corresponde a entidades independientes o puede ser utilizada por múltiples documentos.

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (1fr, 1.3fr, 1.3fr),
    align: (left, left, left),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Colección de origen*], [*Campo de referencia*], [*Colección de destino*]),
    [`matriculas`], [`id_estudiante`], [`estudiantes`],
    [`matriculas`], [`id_escuela`], [`escuelas`],
    [`matriculas`], [`id_asignatura` de cada rendimiento], [`asignaturas`],
    [`apoyos`], [`id_asignatura`], [`asignaturas`],
    [`recomendaciones`], [`id_matricula`], [`matriculas`],
    [`recomendaciones`], [`id_apoyo`], [`apoyos`],
  )
]

Por ejemplo, un estudiante puede encontrarse matriculado en diferentes años académicos. Al mantener sus antecedentes personales en una colección independiente, se evita duplicar esta información en cada matrícula.

De igual manera, las recomendaciones hacen referencia al catálogo de apoyos educativos, evitando almacenar repetidamente sus nombres y descripciones.

== Desnormalización y flexibilidad documental

El modelo incorpora decisiones de desnormalización destinadas a simplificar la organización y recuperación de los datos.

Los cursos se representan directamente mediante códigos dentro de las matrículas y asignaturas, sin utilizar una colección independiente. Esto es posible porque corresponden a un conjunto definido de niveles educativos.

Los rendimientos académicos y diagnósticos se almacenan dentro de las matrículas a las que pertenecen, reduciendo la necesidad de consultar múltiples colecciones para obtener sus antecedentes.

Asimismo, la colección `apoyos` aprovecha la flexibilidad del modelo documental al permitir que sus documentos posean diferentes campos según el tipo de apoyo.

Por ejemplo, una tutoría contiene una referencia a una asignatura:

```json
{
  "_id": 60001,
  "tipo_apoyo": "TUTORIA",
  "nombre": "Tutoria Matematica 1 Basico",
  "descripcion": "Tutoria academica para Matematica de 1 Basico",
  "id_asignatura": 30001
}
```

En cambio, una mentoría no necesita dicha referencia:

```json
{
  "_id": 60073,
  "tipo_apoyo": "MENTORIA",
  "nombre": "Programa de Mentoria",
  "descripcion": "Acompanamiento y orientacion para estudiantes con bajo apoyo en el hogar"
}
```

Ambos documentos pertenecen a la misma colección. La ausencia del campo `id_asignatura` en los apoyos de carácter social permite representar únicamente los atributos pertinentes para cada tipo de apoyo.

== Tipos de datos e identificadores

MongoDB utiliza el formato BSON para almacenar documentos, permitiendo representar diferentes tipos de datos.

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (1fr, 1.45fr),
    align: (left, left),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Tipo de dato BSON*], [*Aplicación en el modelo*]),
    [Entero], [Identificadores numéricos, años académicos y números de semestre.],
    [String], [Nombres, descripciones, códigos y niveles de diagnóstico.],
    [Double], [Promedios académicos.],
    [Date], [Fechas de nacimiento.],
    [Object], [Documentos embebidos de semestres y diagnósticos.],
    [Array], [Conjuntos de rendimientos académicos.],
    [Null], [Ausencia de un diagnóstico o fecha de nacimiento.],
    [ObjectId], [Identificadores de las recomendaciones generadas.],
  )
]

Cada documento principal posee un campo `_id` que permite identificarlo de forma única dentro de su colección.

Las colecciones de escuelas, estudiantes, asignaturas, apoyos y matrículas utilizan identificadores numéricos. Las recomendaciones utilizan identificadores ObjectId generados automáticamente al insertar los documentos.

== Integridad de los datos

A diferencia del modelo relacional, las referencias entre documentos no funcionan como claves foráneas cuya integridad sea controlada automáticamente por el gestor.

Por este motivo, la solución implementa validaciones mediante Python antes de ejecutar determinadas operaciones sobre la base de datos.

Entre las principales validaciones se encuentran:

- Existencia de las entidades referenciadas.
- Correspondencia entre las asignaturas y el curso de la matrícula.
- Promedios académicos comprendidos entre 1,0 y 7,0.
- Semestres correspondientes a los valores 1 y 2.
- Niveles de diagnóstico pertenecientes a los valores BAJO, MEDIO y ALTO.
- Una matrícula por estudiante y año académico.
- Ausencia de rendimientos duplicados por asignatura y semestre.
- Ausencia de recomendaciones duplicadas por matrícula, semestre y apoyo.
- Prevención de la eliminación de estudiantes que poseen matrículas asociadas.

MongoDB garantiza la unicidad del campo `_id` mediante su índice predeterminado. Las demás validaciones son responsabilidad del código desarrollado.

Esta estrategia resulta adecuada para el alcance académico del proyecto, aunque las validaciones implementadas pueden omitirse si se modifica directamente la base de datos sin utilizar las funciones de Python.

== Representación del modelo documental

El modelo documental se representa mediante un diagrama que identifica las seis colecciones, sus campos principales, los documentos embebidos y las referencias existentes. Véase el #link(<anexo-modelo>)[Anexo A].

La colección `matriculas` constituye el elemento central del modelo, debido a que reúne los antecedentes académicos y sociales necesarios para determinar las recomendaciones. La colección `recomendaciones` almacena los resultados del procesamiento y permite relacionarlos con las matrículas y los apoyos educativos correspondientes.
