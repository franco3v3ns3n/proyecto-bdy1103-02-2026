= 3. Desarrollo de packages

== 3.1 Definición y características

Un package es una unidad almacenada de PL/SQL que agrupa procedimientos, funciones y otros elementos relacionados dentro de una misma estructura. Se compone de una especificación, donde se declaran los componentes públicos que pueden utilizarse desde fuera, y un cuerpo, donde se implementan esos componentes y pueden definirse elementos privados para uso interno.

Esta separación permite ofrecer una interfaz de uso sin exponer todos los detalles del procesamiento. En el proyecto se utiliza el package `PKG_APOYO_EDUCATIVO` para reunir las operaciones relacionadas con las recomendaciones de apoyo. Su especificación declara las funciones y los procedimientos públicos, mientras que su cuerpo contiene las implementaciones, un procedimiento auxiliar privado y constantes que representan los límites de las reglas académicas.

== 3.2 Ventajas y desventajas

Entre las ventajas de los packages se encuentran la organización del código, la reutilización de operaciones y la separación entre los componentes públicos y los detalles internos. En este proyecto, `PKG_APOYO_EDUCATIVO` reúne las funciones y los procedimientos relacionados con las recomendaciones, lo que permite utilizarlos desde otros bloques sin repetir su implementación. Además, el procedimiento privado que ajusta las asignaciones mantiene las operaciones de inserción y eliminación dentro del cuerpo del package.

Como desventaja, reunir varias operaciones en una misma unidad exige mantener claras sus responsabilidades y dependencias. Un cambio en la especificación pública puede afectar a los programas que utilizan el package, mientras que un error en su cuerpo puede repercutir en distintas operaciones. Por ello, es necesario comprobar sus funciones y procedimientos y mantener una organización que facilite identificar y corregir problemas.

== 3.3 Organización del código y relación con funciones y procedimientos

La organización de `PKG_APOYO_EDUCATIVO` se distribuye en dos archivos. `02_package_especificacion.sql` declara las funciones públicas `fn_clasificar_promedio` y `fn_total_recomendaciones`, junto con los procedimientos públicos `pr_actualizar_recomendaciones` y `pr_resumen_recomendaciones`. Estas declaraciones establecen qué operaciones pueden invocarse desde fuera del package y qué parámetros requieren. Por su parte, `03_package_cuerpo.sql` contiene sus implementaciones y los componentes de uso interno.

Las funciones realizan tareas específicas que los procedimientos pueden reutilizar. `pr_actualizar_recomendaciones` utiliza `fn_clasificar_promedio` para determinar los apoyos académicos a partir de las notas, mientras que `pr_resumen_recomendaciones` utiliza `fn_total_recomendaciones` para presentar la cantidad general de asignaciones. Así, la clasificación y el conteo quedan definidos en un solo lugar.

El cuerpo también incluye `pr_ajustar_recomendacion`, un procedimiento privado que recibe la decisión de incorporar, retirar o conservar un apoyo y realiza los cambios correspondientes. Además, contiene constantes privadas para los límites de promedio utilizados en la clasificación. Estos elementos no se declaran en la especificación porque solo se necesitan dentro del package. Esta distribución separa la evaluación de las necesidades educativas, la modificación de las asignaciones y la consulta de resultados.

== 3.4 Implementación y utilización de packages


La implementación de `PKG_APOYO_EDUCATIVO` se realiza en dos etapas. Primero se ejecuta `02_package_especificacion.sql`, que crea la interfaz pública mediante `CREATE OR REPLACE PACKAGE`. Después se ejecuta `03_package_cuerpo.sql`, que utiliza `CREATE OR REPLACE PACKAGE BODY` para definir la lógica de sus funciones y procedimientos. Ambos archivos incluyen `SHOW ERRORS` para revisar posibles errores de compilación. Antes de utilizarlos deben estar creadas las tablas y las secuencias de las que dependen.

Una vez instalado, los componentes públicos se invocan mediante el nombre del package seguido del nombre de la operación. Las funciones pueden utilizarse en consultas SQL, mientras que los procedimientos pueden ejecutarse mediante `CALL` o desde bloques PL/SQL. En cambio, `pr_ajustar_recomendacion` solo puede ser llamado por otros componentes del mismo package, ya que no aparece en su especificación.

El archivo `06_pruebas_y_demostraciones.sql` comienza consultando `USER_OBJECTS` para comprobar el estado del package y `USER_ERRORS` para identificar errores de compilación. Luego ejercita las funciones y los procedimientos públicos y comprueba el procesamiento de las recomendaciones. Su última prueba intenta invocar el procedimiento privado desde un bloque externo: se espera el error `PLS-00302`, que demuestra que ese componente no forma parte de la interfaz pública. Este error es intencional y no indica un fallo de instalación del package.

De este modo, la implementación demuestra tanto el uso integrado de funciones y procedimientos como la separación entre operaciones disponibles para otros programas y tareas auxiliares reservadas al procesamiento interno.
