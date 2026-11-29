= 4. Desarrollo de triggers

== 4.1 Definición y características

Un trigger es una unidad almacenada de PL/SQL que se ejecuta automáticamente cuando ocurre un evento definido sobre una tabla, como `INSERT`, `UPDATE` o `DELETE`. Puede configurarse para actuar antes (`BEFORE`) o después (`AFTER`) de la operación. A diferencia de los procedimientos, no necesita ser invocado directamente: la base de datos lo activa cuando se cumple el evento establecido.

Los triggers pueden ejecutarse una vez por sentencia o una vez por cada fila afectada mediante `FOR EACH ROW`. Los de fila permiten consultar los valores involucrados en la operación, por ejemplo con `:NEW` y `:OLD`, mientras que los de sentencia actúan sobre el evento en su conjunto. En este proyecto se utilizan ambos tipos sobre `ASIGNACION_APOYO`: uno valida las asignaciones antes de insertarlas o actualizarlas y otro registra las operaciones realizadas para fines de auditoría.

== 4.2 Ventajas y desventajas

Una ventaja de los triggers es que permiten aplicar controles automáticamente, sin depender de que cada procedimiento o sentencia incluya las mismas validaciones. En este proyecto, el trigger por fila impide registrar apoyos académicos de un curso distinto al de la matrícula. El trigger por sentencia, por su parte, registra las operaciones realizadas sobre las asignaciones y permite mantener un historial básico de actividad.

Como desventaja, los triggers ejecutan acciones que no siempre son visibles en la sentencia que origina el cambio, lo que puede dificultar la identificación de errores y la comprensión del procesamiento. Además, un trigger por sentencia registra el evento aunque este no afecte ninguna fila, por lo que su auditoría no representa la cantidad de asignaciones modificadas. Los registros de auditoría participan en la misma transacción y también se revierten si se ejecuta `ROLLBACK`.

== 4.3 Propósito en el proyecto

Los triggers cumplen dos propósitos complementarios en la gestión de recomendaciones educativas: proteger la coherencia de las asignaciones y registrar las operaciones realizadas sobre ellas. Ambos actúan sobre `ASIGNACION_APOYO`, pero tienen responsabilidades distintas de las funciones y procedimientos encargados de determinar los apoyos que corresponden a cada estudiante.

El trigger `TRG_VALIDA_ASIGNACION_FILA` comprueba, antes de insertar o actualizar una asignación, que el curso de la matrícula coincida con el de la asignatura asociada al apoyo académico. Si detecta una diferencia, rechaza la operación mediante un error. Los apoyos generales, como mentoría y apoyo tecnológico, no están sujetos a esta comparación porque no se asocian a una asignatura específica.

Por su parte, `TRG_AUDITA_ASIGNACION_STMT` registra en `AUDITORIA_ASIGNACION` cada sentencia `INSERT`, `UPDATE` o `DELETE` ejecutada sobre las asignaciones, junto con la fecha y el usuario de la base de datos. Su finalidad es dejar constancia de las operaciones efectuadas, sin registrar el detalle de cada fila modificada. De esta manera, la validación y la auditoría se aplican automáticamente tanto a los procedimientos del sistema como a las modificaciones directas sobre la tabla.

== 4.4 Implementación y utilización de triggers


La validación se implementa en `04_trigger_validacion_fila.sql` mediante `CREATE OR REPLACE TRIGGER TRG_VALIDA_ASIGNACION_FILA`. Se define como `BEFORE INSERT OR UPDATE` sobre `ASIGNACION_APOYO` y utiliza `FOR EACH ROW` para revisar cada registro afectado. A partir de `:NEW.id_matricula` y `:NEW.id_apoyo`, consulta el curso de la matrícula y el de la asignatura asociada al apoyo. Si son diferentes, ejecuta `RAISE_APPLICATION_ERROR(-20010, ...)` e impide la operación. Cuando el apoyo no está asociado a una asignatura, como sucede con la mentoría y el apoyo tecnológico, no se aplica esa comparación.

El archivo `05_trigger_auditoria_sentencia.sql` crea `TRG_AUDITA_ASIGNACION_STMT`, definido como `AFTER INSERT OR UPDATE OR DELETE` sobre la misma tabla, sin `FOR EACH ROW`. Utiliza las condiciones `INSERTING`, `UPDATING` y `DELETING` para identificar la operación y registra un evento en `AUDITORIA_ASIGNACION`. El identificador se obtiene de `SEQ_AUDITORIA_ASIGNACION`; además, se almacenan la fecha mediante `SYSDATE` y el usuario mediante `USER`. Para instalar ambos triggers deben existir previamente la tabla principal, la tabla de auditoría y la secuencia correspondiente.

Las demostraciones se incluyen en `06_pruebas_y_demostraciones.sql`. Primero se intenta insertar una asignación con un apoyo académico perteneciente a otro curso: se espera el error `-20010` y se comprueba que el registro no se haya incorporado. También se verifica que los apoyos generales sean aceptados. Luego se ejecuta un `UPDATE` que afecta cinco filas; las comprobaciones esperan un único evento de auditoría por la sentencia, aunque la validación por fila actúe sobre cada registro. Otra prueba ejecuta un `UPDATE` sin filas afectadas y verifica que igualmente se registre un evento por sentencia.

Finalmente, se prueba una actualización de varias filas que contiene una asignación incompatible. Se espera que se rechace la sentencia completa, sin cambios parciales ni un evento de auditoría persistente. Las pruebas utilizan `ROLLBACK` para revertir las modificaciones controladas y sus registros de auditoría. Estas comprobaciones permiten distinguir el comportamiento de ambos tipos de triggers y verificar que sus controles actúan automáticamente sobre las asignaciones.
