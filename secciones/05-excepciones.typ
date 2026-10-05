= 5. Integración del control de excepciones

== 5.1 Excepciones predefinidas por Oracle

Las excepciones permiten controlar situaciones que
interrumpen la ejecución normal de un bloque PL/SQL. En lugar de dejar que el
error termine el proceso sin tratamiento, la sección EXCEPTION permite
identificar la condición ocurrida y responder de forma controlada.

El archivo BLOQUE\_6\_EXCEPCION\_NO\_DATA\_FOUND.sql utiliza la
excepción predefinida NO\_DATA\_FOUND. El bloque intenta consultar el diagnóstico
de un estudiante para un semestre determinado. Si no existe un registro que
cumpla las condiciones, Oracle genera esta excepción y el bloque informa que no
se encontraron datos para el período solicitado. El caso utilizado corresponde
a un estudiante retirado que no posee diagnóstico para el segundo semestre.

El archivo
BLOQUE\_7\_EXCEPCION\_TOO\_MANY\_ROWS.sql utiliza TOO\_MANY\_ROWS. Esta
excepción ocurre cuando un SELECT INTO, diseñado para recibir una sola fila,
obtiene más de un resultado. En el proyecto se utiliza para demostrar que un
estudiante puede tener varios apoyos activos o recomendados y que una consulta
que espera un único apoyo debe controlar esa situación.

Ambos bloques incluyen además WHEN OTHERS como tratamiento
general para errores distintos de los previstos específicamente.

== 5.2 Excepción definida por el usuario

Las excepciones definidas por el usuario permiten
representar situaciones que no constituyen necesariamente un error para Oracle,
pero que sí incumplen una regla del negocio.

El archivo BLOQUE\_8\_EXCEPCION\_USUARIO\_CURSO\_APOYO.sql valida
que un apoyo académico corresponda al mismo nivel de curso de la matrícula del
estudiante. Para ello obtiene el curso asociado a la matrícula y el curso de la
asignatura relacionada con el apoyo.

Si ambos cursos son distintos, el bloque ejecuta una
excepción definida como ex\_apoyo\_curso\_invalido. La prueba utiliza una
matrícula de 7.° básico junto con un apoyo de Matemática de 1.° medio, lo que
permite detectar una combinación que sería válida desde el punto de vista de
las claves existentes, pero incorrecta para el funcionamiento del sistema.

Los apoyos transversales, como mentoría y apoyo tecnológico,
no están asociados a una asignatura específica. Por esta razón, la comparación
de cursos solo se aplica cuando el apoyo posee una asignatura relacionada.

== 5.3 Aporte del control de excepciones

El manejo de excepciones permite distinguir entre problemas
propios de la ejecución y situaciones específicas del negocio. NO\_DATA\_FOUND y
TOO\_MANY\_ROWS controlan condiciones reconocidas directamente por Oracle,
mientras que la excepción definida por el usuario representa una regla
particular del proyecto.

Este tratamiento evita que determinadas situaciones
produzcan resultados ambiguos o continúen sin ser identificadas. También
permite entregar mensajes más claros sobre la causa del problema y mantener un
mayor control sobre el procesamiento.

En el proyecto, las excepciones no se utilizan únicamente
para evitar que los bloques terminen con un error. También permiten validar los
supuestos bajo los cuales se procesan los datos y detectar situaciones que
podrían afectar la consistencia de la información generada.

