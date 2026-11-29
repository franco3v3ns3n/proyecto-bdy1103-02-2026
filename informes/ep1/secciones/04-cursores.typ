= 4. Desarrollo de bloques PL/SQL con cursores explícitos

== 4.1 Uso de cursores explícitos

Un cursor explícito permite controlar el procesamiento de
una consulta que devuelve varias filas. A diferencia de un SELECT INTO,
utilizado cuando se espera un único registro, el cursor permite recuperar los
resultados de forma sucesiva y aplicar una acción a cada uno.

En los bloques desarrollados se utiliza la secuencia OPEN,
FETCH y CLOSE. Además, el atributo %NOTFOUND permite detectar cuándo ya no
quedan registros por procesar.

Este mecanismo resulta útil en el proyecto porque un
estudiante puede tener varias asignaturas, resultados académicos o apoyos
asociados. En estos casos no basta con recuperar una sola fila, sino que es
necesario recorrer un conjunto de datos relacionados.

== 4.2 Cursor explícito sin parámetros

El archivo BLOQUE\_3\_CURSOR\_EXPLICITO\_SIN\_PARAMETROS.sql
utiliza un cursor cuya consulta está definida completamente dentro del bloque.

Este cursor obtiene los apoyos del año 2026 que se
encuentran en estado RECOMENDADO o ASIGNADO. Para ello relaciona
ASIGNACION\_APOYO, MATRICULA, ESTUDIANTE y APOYO\_EDUCATIVO, recuperando el
estudiante, el apoyo, el semestre, la prioridad y su estado.

El bloque permite recorrer todos los resultados que cumplen
estas condiciones sin conocer previamente cuántas filas serán obtenidas. Al no
utilizar parámetros, los criterios de búsqueda permanecen fijos mientras no se
modifique la definición del cursor.

== 4.3 Cursor explícito con parámetros

El archivo BLOQUE\_4\_CURSOR\_EXPLICITO\_CON\_PARAMETROS.sql
utiliza un cursor que recibe como parámetros el identificador de una matrícula
y un semestre.

A partir de estos valores se consultan las asignaturas y
promedios registrados en RENDIMIENTO\_ACADEMICO. Aunque la prueba utiliza una
matrícula y semestre determinados, el mismo cursor puede ejecutarse con otros
valores sin cambiar su definición.

El uso de parámetros mejora la reutilización del bloque y
permite aplicar la misma lógica de procesamiento a distintos estudiantes y
períodos. Esta característica también facilita su utilización dentro de ciclos
anidados.

== 4.4 Cursores y loops anidados

El archivo BLOQUE\_5\_CURSORES\_Y\_LOOPS\_ANIDADOS.sql combina
dos cursores para procesar información en distintos niveles.

El cursor exterior recorre las matrículas de estudiantes
activos del año 2026 y obtiene información como el estudiante, la escuela y el
curso. Por cada matrícula encontrada, un segundo cursor recibe su identificador
como parámetro y consulta las asignaturas y promedios del primer semestre.

De esta forma, el primer ciclo determina qué estudiante se
está procesando y el segundo analiza sus resultados académicos. Dentro del
cursor interior se cuentan las asignaturas cuyo promedio es inferior a 4,0. Al
terminar el recorrido de cada estudiante, el bloque informa cuántas asignaturas
presentan bajo rendimiento.

Este procesamiento requiere loops anidados porque existe una
relación de uno a varios: una matrícula puede tener varios registros de
rendimiento asociados. El cursor parametrizado permite conservar esa relación
sin crear una consulta distinta para cada estudiante.

== 4.5 Justificación del uso de cursores en el proyecto

Los cursores explícitos se utilizan cuando los resultados
necesitan ser procesados individualmente mediante lógica PL/SQL. En este
proyecto permiten recorrer apoyos, consultar rendimientos para distintas
matrículas y analizar las asignaturas de varios estudiantes.

El cursor sin parámetros responde a una consulta con
condiciones fijas, mientras que el cursor con parámetros permite reutilizar la
misma lógica con distintos valores. Los cursores anidados amplían este
procesamiento al trabajar con conjuntos de datos relacionados, como estudiantes
y sus respectivos rendimientos.

Su uso se justifica cuando cada fila requiere una acción o
evaluación particular. Si una operación pudiera resolverse completamente
mediante una única instrucción SQL, agregar un cursor no aportaría una ventaja
clara.

En conjuntos de datos mayores, los cursores permiten
controlar el procesamiento progresivo de las filas. Sin embargo, cuando una
operación puede resolverse directamente mediante SQL sobre todo el conjunto,
esta alternativa puede ser más eficiente que procesar cada registro
individualmente.

