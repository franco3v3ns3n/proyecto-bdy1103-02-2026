= 6. Evaluación de procedimientos, funciones y packages

== 6.1 Función almacenada

Una función almacenada permite encapsular una operación que
recibe datos de entrada y devuelve un valor. En el proyecto se utiliza
BLOQUE\_9\_FUNCION\_DETERMINAR\_APOYO\_ACADEMICO.sql para clasificar la necesidad de
apoyo académico a partir del promedio de una asignatura.

La función determinar\_apoyo\_academico aplica las reglas
definidas para el proyecto. Si el promedio es inferior a 4,0 devuelve
TUTORIA\_Y\_MATERIAL; si se encuentra entre 4,0 y 4,9 devuelve
MATERIAL\_EDUCATIVO; y desde 5,0 devuelve SIN\_APOYO.

Su uso evita repetir esta clasificación en distintos
procesos. Si en una etapa posterior cambian los rangos definidos, la regla
puede modificarse en un único lugar y los procesos que utilizan la función
recibirán el nuevo resultado.

== 6.2 Procedimiento almacenado

Un procedimiento almacenado permite ejecutar una tarea
formada por varios pasos y puede modificar información de la base de datos. En
el proyecto, BLOQUE\_10\_PROCEDIMIENTO\_GENERAR\_RECOMENDACIONES.sql contiene el
procedimiento generar\_recomendaciones\_apoyo.

El procedimiento recibe una matrícula y un semestre, obtiene
el diagnóstico correspondiente y recorre los rendimientos académicos del
período. Para cada asignatura utiliza la función anterior para determinar la
necesidad académica y, según el resultado, registra las recomendaciones
correspondientes en ASIGNACION\_APOYO. También considera las condiciones
relacionadas con apoyo en el hogar y acceso a recursos.

Su implementación se justifica porque la generación de
recomendaciones corresponde a una tarea repetitiva que puede ejecutarse para
diferentes estudiantes y períodos. La función se ocupa de clasificar el
rendimiento, mientras que el procedimiento coordina el proceso completo y
realiza los registros necesarios.

En esta primera versión, el procedimiento analiza
principalmente el período recibido como parámetro. La comparación con semestres
o años anteriores queda como una extensión futura que permitiría incorporar la
evolución del rendimiento en la toma de decisiones.

== 6.3 Package

Un package permite agrupar procedimientos, funciones y otros
elementos relacionados bajo una misma unidad lógica.
BLOQUE\_11\_PACKAGE\_APOYOS\_EDUCATIVOS.sql reúne operaciones vinculadas con el
análisis y generación de apoyos educativos.

En el estado actual del proyecto, la cantidad de funciones y
procedimientos todavía es reducida, por lo que el package no es indispensable
para que la solución funcione. Su principal valor aparece como estrategia de
crecimiento: si posteriormente se incorporan nuevos cálculos, validaciones o
procesos relacionados con los apoyos, estos pueden mantenerse organizados
dentro de una misma unidad.

Esta organización también facilita identificar qué
operaciones pertenecen al mismo proceso y reduce la dispersión del código a
medida que la solución aumenta en tamaño. Por esta razón, el package se
considera especialmente útil para las etapas posteriores del proyecto.

== 6.4 Interacción entre los componentes

La función, el procedimiento y el package cumplen responsabilidades diferentes
dentro de una misma solución. La función concentra la clasificación del
rendimiento académico, mientras que el procedimiento utiliza esa clasificación
junto con los datos del diagnóstico para generar recomendaciones.

El package permite organizar estas operaciones relacionadas bajo una misma
unidad y ofrece una estructura que puede ampliarse en etapas posteriores. De
esta forma, la clasificación de las necesidades académicas y la generación de
recomendaciones pueden mantenerse relacionadas sin concentrar toda la lógica en
un único bloque.

Esta separación facilita que cada componente pueda modificarse o ampliarse
según su responsabilidad. Una regla de clasificación puede ajustarse en la
función, mientras que el procedimiento puede evolucionar para incorporar nuevas
etapas de procesamiento sin necesidad de redefinir toda la estructura.

== 6.5 Beneficios, limitaciones y proyección

Las funciones y procedimientos favorecen la reutilización
porque permiten centralizar reglas y procesos que podrían ejecutarse desde
distintos bloques o aplicaciones. Esto facilita el mantenimiento, especialmente
cuando una regla de negocio debe modificarse en el futuro.

Los packages aportan organización cuando aumenta la cantidad
de componentes relacionados. Sin embargo, utilizarlos para agrupar una cantidad
muy pequeña de lógica puede agregar estructura innecesaria. En este proyecto su
utilidad es mayor como base para el crecimiento posterior que como una
necesidad inmediata.


También deben considerarse el rendimiento y la seguridad. Un
procedimiento que ejecute muchas consultas por cada registro puede
aumentar el costo del procesamiento cuando crece el volumen de datos. Además,
el acceso a procedimientos, funciones y packages debe administrarse mediante
permisos adecuados para evitar que usuarios no autorizados ejecuten operaciones
que modifiquen información.

Como mejora futura, el procesamiento podría incorporar la
comparación entre períodos académicos. La base ya conserva rendimientos por año
y semestre, por lo que sería posible detectar si un estudiante está mejorando,
manteniendo o reduciendo su desempeño. Esta información permitiría complementar
las reglas actuales y ofrecer apoyos basados no solo en el resultado presente,
sino también en su evolución. El caso también contempla seguimiento del
progreso y apoyo personalizado, por lo que esta extensión resulta coherente con
el desarrollo posterior de la plataforma.

