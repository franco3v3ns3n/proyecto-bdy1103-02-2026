= 1. Introducción

== 1.1 Descripción del proyecto y contexto de negocio

El proyecto se basa en el caso de una plataforma de apoyo educativo dirigida a estudiantes de escuelas públicas de un distrito con recursos limitados en África subsahariana. Su propósito es facilitar la identificación de necesidades académicas y de acceso a recursos, para orientar recomendaciones de apoyo de acuerdo con la situación de cada estudiante.

La base de datos reúne información sobre escuelas, estudiantes, cursos, matrículas y asignaturas, además de los promedios académicos y diagnósticos registrados por semestre. Estos diagnósticos consideran el apoyo disponible en el hogar, la situación socioeconómica y el acceso a recursos. El sistema dispone de un catálogo de tutorías, materiales educativos, mentorías y apoyos tecnológicos que pueden recomendarse según criterios definidos.

En esta segunda etapa se incorpora procesamiento mediante PL/SQL para actualizar las recomendaciones de un año y semestre determinados, consultar sus resultados y aplicar controles sobre las asignaciones. Para ello se utilizan funciones, procedimientos, un package y triggers. La solución se concentra en generar y mantener registros de recomendaciones a partir de los datos almacenados; no contempla la prestación efectiva de tutorías ni la distribución física de recursos.

== 1.2 Objetivo y alcance

El objetivo de esta etapa es implementar unidades almacenadas PL/SQL que permitan generar, consultar y mantener actualizadas las recomendaciones de apoyo educativo a partir del rendimiento académico y los diagnósticos de los estudiantes. Se busca organizar el procesamiento mediante funciones y procedimientos reunidos en un package, además de incorporar controles y registros de auditoría mediante triggers.

El procesamiento se realiza para un año y semestre determinados. Según las reglas definidas, un promedio inferior a 5,0 requiere material educativo y uno inferior a 4,0 requiere también tutoría. Un nivel BAJO de apoyo en el hogar da lugar a mentoría, mientras que la combinación de situación socioeconómica BAJA y acceso a recursos BAJO requiere apoyo tecnológico. Al ejecutar la actualización, el sistema agrega las recomendaciones faltantes, retira las que dejan de corresponder y conserva las válidas, sin modificar otros períodos. También permite contar las recomendaciones registradas y presentar un resumen por escuela, período y tipo de apoyo.

El alcance incluye la validación de la correspondencia entre el curso y los apoyos académicos asignados, así como el registro de las operaciones realizadas sobre las asignaciones. Las modificaciones quedan sujetas a la confirmación o reversión de la transacción por parte de quien ejecuta el proceso. La solución no administra la entrega efectiva de recursos, los horarios de tutorías ni mecanismos de inteligencia artificial.

== 1.3 Datos a procesar e información requerida

El procesamiento utiliza las matrículas para identificar el estudiante, la escuela, el curso y el año académico correspondiente. A través de las asignaturas y de la tabla RENDIMIENTO_ACADEMICO, obtiene los promedios de cada semestre. La tabla DIAGNOSTICO_ESTUDIANTE aporta los niveles de apoyo en el hogar, situación socioeconómica y acceso a recursos. Por su parte, APOYO_EDUCATIVO contiene las alternativas disponibles: tutorías y materiales asociados a asignaturas, además de mentoría y apoyo tecnológico de carácter general.

Con estos datos, el sistema determina qué recomendaciones corresponden a cada matrícula y semestre. Los resultados se almacenan en ASIGNACION_APOYO, donde cada registro vincula una matrícula con un apoyo educativo y un semestre. La actualización requiere identificar tanto las recomendaciones que deben incorporarse como las que deben retirarse o conservarse. También se necesita conocer el total de recomendaciones registradas y disponer de un resumen agrupado por año, semestre, escuela y tipo de apoyo.

Finalmente, el sistema utiliza AUDITORIA_ASIGNACION para registrar el tipo de operación realizada sobre las asignaciones, la fecha y el usuario de la base de datos. Este registro se efectúa por sentencia INSERT, UPDATE o DELETE, no por cada fila afectada. Asimismo, antes de insertar o actualizar una asignación, se comprueba que los apoyos vinculados a una asignatura correspondan al curso de la matrícula.

== 1.4 Tecnologías utilizadas

La solución utiliza Oracle Database como sistema gestor de base de datos relacional. Mediante SQL se crean las tablas, se establecen sus restricciones y se incorporan los registros de prueba. El procesamiento se desarrolla en PL/SQL, utilizando funciones, procedimientos y un package para organizar las reglas de recomendación, además de triggers para validar asignaciones y registrar operaciones de auditoría.

Los scripts están organizados en archivos independientes para facilitar su instalación y revisión. Se emplea Oracle SQL Developer como entorno de trabajo para ejecutar sentencias y bloques PL/SQL, consultar resultados y realizar las demostraciones previstas.
