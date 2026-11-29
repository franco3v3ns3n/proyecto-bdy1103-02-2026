= 2. Desarrollo de funciones y procedimientos

== 2.1 Funciones: definición y características

Una función almacenada es una unidad de programación PL/SQL que realiza una operación y devuelve un valor mediante la instrucción `RETURN`. Puede recibir parámetros de entrada o ejecutarse sin ellos. Al quedar almacenada en la base de datos, su lógica puede reutilizarse desde distintos bloques PL/SQL y, cuando cumple las condiciones correspondientes, desde consultas SQL.

Las funciones permiten concentrar cálculos y consultas que deben producir un resultado específico, evitando repetir las mismas instrucciones. En este proyecto se utilizan para clasificar un promedio académico según las reglas de apoyo educativo y para obtener la cantidad total de recomendaciones registradas. Ambas funciones forman parte de la interfaz pública del package del sistema.

== 2.2 Funciones: ventajas y desventajas

Las principales ventajas de las funciones son la reutilización del código, la organización de tareas específicas y la consistencia de los resultados. En este proyecto, la clasificación de promedios se define en un único lugar, de modo que puede utilizarse desde otros componentes sin repetir las reglas académicas. Asimismo, la función que cuenta las recomendaciones permite consultar el total registrado mediante SQL o PL/SQL.

Como limitación, una función devuelve un valor y no resulta adecuada para un proceso que debe incorporar o retirar múltiples asignaciones; esas operaciones se realizan mediante procedimientos. Además, sus resultados dependen de los datos y criterios definidos. Si cambian las reglas académicas, será necesario actualizar la clasificación, mientras que el conteo refleja las recomendaciones efectivamente almacenadas al momento de la consulta, no las que aún están pendientes de generar.

== 2.3 Implementación y utilización de funciones

Las dos funciones se declaran en la especificación de `PKG_APOYO_EDUCATIVO` (archivo `02_package_especificacion.sql`) y se implementan en su cuerpo (archivo `03_package_cuerpo.sql`). Al ser públicas, pueden invocarse tanto desde otros componentes del package como desde sentencias SQL y bloques PL/SQL.

La función `fn_clasificar_promedio` recibe un promedio mediante un parámetro `IN` y devuelve una clasificación de tipo `VARCHAR2`. Si el valor es inferior a 4,0, retorna `TUTORIA_Y_MATERIAL`; si es igual o superior a 4,0 e inferior a 5,0, retorna `MATERIAL_EDUCATIVO`; en los demás casos válidos, retorna `SIN_APOYO`. Antes de clasificar, comprueba que el promedio no sea nulo y que esté entre 1,0 y 7,0; de lo contrario, genera un error mediante `RAISE_APPLICATION_ERROR`. Esta función también es utilizada por el procedimiento que actualiza las recomendaciones.

La función `fn_total_recomendaciones` no recibe parámetros. Ejecuta una consulta `SELECT COUNT(*) INTO` sobre `ASIGNACION_APOYO` y devuelve el número de recomendaciones almacenadas. El total corresponde a registros de asignación, no a la cantidad de estudiantes, y puede variar después de procesar un período.

El archivo `06_pruebas_y_demostraciones.sql` incluye llamadas desde SQL para comprobar ambas funciones. Por ejemplo:

```sql
SELECT
    PKG_APOYO_EDUCATIVO.fn_clasificar_promedio(3.99) AS menor_4,
    PKG_APOYO_EDUCATIVO.fn_clasificar_promedio(4.00) AS limite_4,
    PKG_APOYO_EDUCATIVO.fn_clasificar_promedio(4.99) AS menor_5,
    PKG_APOYO_EDUCATIVO.fn_clasificar_promedio(5.00) AS limite_5
FROM dual;

SELECT PKG_APOYO_EDUCATIVO.fn_total_recomendaciones()
       AS total_recomendaciones
FROM dual;
```

En la primera consulta se esperan, respectivamente, `TUTORIA_Y_MATERIAL`, `MATERIAL_EDUCATIVO`, `MATERIAL_EDUCATIVO` y `SIN_APOYO`, con lo que se comprueban los límites de clasificación. La segunda consulta devuelve el total existente al momento de ejecutarse. El mismo archivo contempla el uso de la clasificación sobre rendimientos almacenados y una llamada desde PL/SQL; estas pruebas permiten demostrar la reutilización de las funciones sin duplicar sus reglas.

== 2.4 Procedimientos: definición y características

Un procedimiento almacenado es una unidad de programación PL/SQL que ejecuta una serie de instrucciones para realizar una tarea. A diferencia de una función, no está obligado a devolver un valor mediante `RETURN`. Puede recibir parámetros `IN`, `OUT` o `IN OUT`, según necesite obtener datos de entrada, entregar resultados o modificar valores proporcionados por el bloque que lo invoca. También puede utilizar consultas, condiciones, ciclos y operaciones sobre las tablas de la base de datos.

En este proyecto, los procedimientos organizan el procesamiento de las recomendaciones educativas. Uno recibe el año y el semestre para actualizar las asignaciones del período seleccionado, mientras que otro presenta un resumen general sin requerir parámetros. Ambos se declaran como componentes públicos del package. Además, se utiliza un procedimiento privado para aplicar las incorporaciones y eliminaciones determinadas durante la actualización.

== 2.5 Procedimientos: ventajas y desventajas

Los procedimientos permiten reunir varias operaciones en una tarea definida y reutilizable. En este proyecto, la actualización de recomendaciones aplica las mismas reglas a las matrículas de un período, incorpora los apoyos faltantes y elimina los que ya no corresponden. Al recibir el año y el semestre como parámetros, puede ejecutarse para distintos períodos sin duplicar el código. Además, el procedimiento de resumen facilita consultar los resultados del procesamiento.

Como desventaja, los procedimientos que modifican datos requieren pruebas y controles para evitar cambios incorrectos. Su funcionamiento depende de que la información académica y los diagnósticos del período estén disponibles y sean consistentes. También es necesario controlar la transacción, ya que las incorporaciones y eliminaciones efectuadas deben confirmarse o revertirse según corresponda.

== 2.6 Implementación y utilización de procedimientos

El package `PKG_APOYO_EDUCATIVO` declara dos procedimientos públicos en `02_package_especificacion.sql`, implementados en `03_package_cuerpo.sql`. El primero realiza el procesamiento de las asignaciones y el segundo presenta los resultados existentes. Además, el cuerpo del package contiene un procedimiento privado que apoya la actualización.

El procedimiento `pr_actualizar_recomendaciones` recibe el año y el semestre mediante parámetros `IN`. Antes de procesar, valida que se haya indicado un año, que el semestre sea 1 o 2 y que existan matrículas para ese año. Luego recorre las matrículas seleccionadas con un cursor y consulta el diagnóstico del período. Mediante un segundo cursor parametrizado revisa los apoyos del catálogo y determina cuáles corresponden según los promedios académicos y los niveles registrados en el diagnóstico. Para los apoyos por asignatura utiliza la función `fn_clasificar_promedio`.

La incorporación o eliminación de cada recomendación se delega al procedimiento privado `pr_ajustar_recomendacion`. Este recibe la decisión calculada y verifica si la asignación existe: inserta las recomendaciones faltantes, elimina las que dejan de corresponder y no modifica las que ya son válidas. Utiliza una secuencia para generar los identificadores nuevos y `SQL%ROWCOUNT` para contabilizar las altas y bajas. Al finalizar, el procedimiento público muestra por `DBMS_OUTPUT` las matrículas procesadas y las recomendaciones agregadas, retiradas y conservadas. No ejecuta `COMMIT`, por lo que la confirmación o reversión queda a cargo de quien lo invoca.

El procedimiento `pr_resumen_recomendaciones` no recibe parámetros ni modifica registros. Consulta las recomendaciones existentes, las agrupa por año, semestre, escuela y tipo de apoyo, y presenta las cantidades mediante `DBMS_OUTPUT`. También utiliza `fn_total_recomendaciones` para mostrar el total general. Si no existen asignaciones, informa que todavía no hay recomendaciones registradas.

El archivo `06_pruebas_y_demostraciones.sql` incluye llamadas a ambos procedimientos. Por ejemplo:

```sql
CALL PKG_APOYO_EDUCATIVO.pr_actualizar_recomendaciones(2026, 1);

CALL PKG_APOYO_EDUCATIVO.pr_resumen_recomendaciones();
```

Las pruebas también ejecutan dos veces la actualización de un mismo período para comprobar que la segunda ejecución no genere duplicados ni modificaciones innecesarias. Otros casos controlados verifican cambios de promedios y diagnósticos, la conservación de identificadores y la protección de otros años y semestres. Los cambios utilizados en estas demostraciones se revierten mediante `ROLLBACK`.
