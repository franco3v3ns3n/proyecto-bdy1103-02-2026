= 2. Diferencias entre bases de datos relacionales y no relacionales

== 2.1 Bases de datos relacionales

Las bases de datos relacionales organizan la información mediante tablas compuestas por filas y columnas. Cada tabla representa una entidad del modelo de datos y puede relacionarse con otras mediante claves primarias y foráneas.

Estas bases de datos utilizan SQL como lenguaje de consulta y manipulación de datos. Se caracterizan por disponer de un esquema definido, restricciones de integridad y mecanismos de control de transacciones basados en las propiedades ACID: atomicidad, consistencia, aislamiento y durabilidad.

Oracle Database, PostgreSQL y MySQL son ejemplos de sistemas gestores de bases de datos relacionales.

== 2.2 Bases de datos no relacionales

Las bases de datos no relacionales, también denominadas NoSQL, almacenan la información mediante modelos alternativos al modelo relacional, como documentos, pares clave-valor, grafos y familias de columnas.

Se caracterizan por ofrecer mayor flexibilidad en la estructura de los datos y facilitar, según la tecnología utilizada, la escalabilidad horizontal mediante la incorporación de nuevos nodos.

En el caso de MongoDB, la información se organiza en colecciones de documentos BSON, los cuales pueden contener campos, arreglos y documentos embebidos. Los documentos de una misma colección pueden presentar estructuras diferentes según las necesidades del negocio.

== 2.3 Ventajas y desventajas

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (1fr, 1.3fr, 1.3fr),
    align: (left, left, left),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Característica*], [*Bases de datos relacionales*], [*Bases de datos no relacionales*]),
    [Organización], [Tablas, filas y columnas.], [Documentos, grafos, pares clave-valor y otros modelos.],
    [Esquema], [Estructura previamente definida.], [Mayor flexibilidad estructural.],
    [Consultas], [Lenguaje SQL.], [Dependen del sistema gestor utilizado.],
    [Integridad referencial], [Claves foráneas y restricciones.], [Depende del modelo y de los mecanismos implementados.],
    [Escalabilidad], [Tradicionalmente vertical.], [Frecuentemente orientada a la escalabilidad horizontal.],
    [Transacciones], [Garantías ACID.], [Garantías variables según la tecnología.],
  )
]

*Ventajas de las bases de datos relacionales:*

- Permiten mantener la integridad de los datos mediante restricciones.
- Proporcionan mecanismos de control de transacciones.
- Facilitan consultas que involucran relaciones entre distintas entidades.
- Utilizan un lenguaje ampliamente estandarizado.

*Desventajas de las bases de datos relacionales:*

- Los cambios estructurales pueden requerir modificaciones del esquema.
- La información distribuida entre múltiples tablas puede requerir consultas con varias uniones.
- La escalabilidad horizontal puede presentar mayor complejidad.

*Ventajas de las bases de datos no relacionales:*

- Permiten adaptar la estructura de los datos a diferentes necesidades.
- Facilitan el almacenamiento conjunto de información relacionada.
- Pueden favorecer el rendimiento cuando el modelo se diseña según los patrones de consulta.
- Ofrecen alternativas de escalabilidad horizontal.

*Desventajas de las bases de datos no relacionales:*

- No disponen de un lenguaje de consulta universal equivalente a SQL.
- La desnormalización puede introducir redundancia.
- La integridad entre entidades puede requerir validaciones adicionales.
- Las garantías transaccionales varían entre los distintos sistemas gestores.

== 2.4 Aplicabilidad y casos de uso en la industria

La elección entre una base de datos relacional y una no relacional depende de factores como la estructura de la información, los patrones de acceso, el volumen de datos, las necesidades de consistencia y los requerimientos de escalabilidad.

Las bases de datos relacionales son preferibles cuando existen relaciones bien definidas y se requiere un control estricto sobre la integridad y las transacciones. Por su parte, las bases de datos no relacionales resultan convenientes cuando se necesita mayor flexibilidad estructural o cuando la información puede organizarse según patrones específicos de consulta.

#block[
  #set text(size: 9.5pt)
  #set par(justify: false, leading: 0.5em)
  #table(
    columns: (1fr, 1.3fr, 1.3fr),
    align: (left, left, left),
    inset: 5pt,
    stroke: 0.5pt,
    table.header([*Caso de uso*], [*Modelo preferente*], [*Justificación*]),
    [Sistemas financieros], [Relacional], [Consistencia y control de transacciones monetarias.],
    [Sistemas ERP], [Relacional], [Gestión de información empresarial relacionada.],
    [Gestión de inventarios], [Relacional], [Integridad entre productos, existencias y movimientos.],
    [Internet de las cosas (IoT)], [No relacional], [Manejo de datos generados continuamente por dispositivos.],
    [Catálogos de productos], [No relacional documental], [Productos con diferentes características y atributos.],
    [Aplicaciones de mensajería], [No relacional], [Necesidad de gestionar grandes cantidades de mensajes y facilitar su escalabilidad.],
  )
]

Estas preferencias no son exclusivas, ya que ambos tipos de bases de datos pueden utilizarse en distintos escenarios dependiendo de los requerimientos específicos.

== 2.5 Aplicación de una base de datos no relacional en el proyecto

En el proyecto de apoyo educativo se utiliza MongoDB para almacenar y gestionar los antecedentes académicos y sociales de los estudiantes.

En un modelo relacional, las matrículas, los rendimientos académicos y los diagnósticos semestrales se representan mediante tablas independientes vinculadas por claves foráneas. Para obtener los antecedentes completos de una matrícula, puede ser necesario consultar y relacionar estas tablas.

En el modelo documental implementado, los rendimientos y diagnósticos se almacenan dentro del documento de la matrícula correspondiente, organizados por semestre. Esto permite recuperar conjuntamente los antecedentes necesarios para determinar las recomendaciones educativas.

Por ejemplo, mediante la siguiente consulta se obtiene el documento de una matrícula junto con sus antecedentes académicos y sociales:

```python
base.matriculas.find_one({"_id": 20002})
```

La flexibilidad documental también se aprovecha en el catálogo de apoyos educativos. Las tutorías y los materiales educativos contienen una referencia a la asignatura correspondiente, mientras que las mentorías y los apoyos tecnológicos no necesitan dicho campo.

La elección de MongoDB responde principalmente a la posibilidad de organizar información relacionada dentro de un mismo documento y adaptar su estructura a las necesidades del negocio. No se fundamenta en la necesidad de procesar grandes volúmenes de datos.

Como contrapartida, la solución incorpora validaciones mediante Python para mantener la coherencia de las referencias entre colecciones y controlar el cumplimiento de las reglas de negocio.
