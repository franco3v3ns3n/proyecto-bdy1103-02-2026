= 2. Contexto del negocio, datos e información requerida

== 2.1 Contexto del negocio

El caso de estudio plantea la creación de una plataforma de
apoyo educativo para estudiantes de escuelas públicas ubicadas en una región
desfavorecida del África subsahariana. El problema central se relaciona con el
bajo rendimiento académico, la falta de apoyo educativo en el hogar y la
desigualdad en el acceso a recursos y oportunidades de aprendizaje. Estas
condiciones también se asocian con dificultades para mantener la continuidad
escolar de los estudiantes.

La solución propuesta en el caso considera tutorías en
línea, recursos educativos adicionales, programas de mentoría, seguimiento del
progreso y apoyo personalizado. A partir de estas necesidades, el proyecto
desarrollado se concentra en la parte de procesamiento de información:
registrar antecedentes académicos y de contexto del estudiante, analizarlos y
utilizarlos para detectar cuándo puede ser necesario algún tipo de apoyo.

El sistema no busca reemplazar la evaluación realizada por
docentes o equipos educativos. Su función es organizar la información
disponible y facilitar la identificación de necesidades mediante reglas
definidas. De esta forma, los datos almacenados pueden transformarse en
información útil para orientar decisiones sobre tutorías, materiales
educativos, mentoría y apoyo tecnológico.

== 2.2 Datos que procesa la solución

La base de datos organiza la información en distintas
entidades relacionadas entre sí. ESTUDIANTE almacena los datos básicos de cada
alumno y su estado dentro del sistema educativo. ESCUELA identifica los
establecimientos considerados, mientras que CURSO representa los niveles
académicos utilizados en el modelo.

La trayectoria anual de cada estudiante se registra mediante
MATRICULA. Esta tabla relaciona al estudiante con una escuela, un curso y un
año determinado. Esta separación permite conservar información histórica y
representar situaciones como avance de curso, repitencia o cambio de
establecimiento sin modificar los datos generales del estudiante.

Las asignaturas disponibles para cada nivel se almacenan en
ASIGNATURA. Sobre esta estructura, RENDIMIENTO\_ACADEMICO registra el promedio
consolidado de cada asignatura por semestre. El proyecto utiliza estos
promedios para identificar estudiantes que podrían necesitar refuerzo
académico.

La situación del estudiante no se analiza únicamente a
partir de sus notas. DIAGNOSTICO\_ESTUDIANTE registra tres antecedentes
adicionales por matrícula y semestre: nivel de apoyo en el hogar, nivel
socioeconómico y nivel de acceso a recursos. Estos valores se almacenan como
categorías BAJO, MEDIO o ALTO y representan resultados de una evaluación
previa. El proyecto no define la metodología utilizada para obtener estas
categorías, sino que las utiliza como datos de entrada para el procesamiento.

Los tipos de apoyo disponibles se almacenan en
APOYO\_EDUCATIVO. Los apoyos académicos, como tutorías y materiales educativos,
están asociados a una asignatura determinada. La mentoría y el apoyo
tecnológico son transversales, por lo que no se relacionan con una asignatura
específica.

Finalmente, ASIGNACION\_APOYO registra los apoyos
recomendados o entregados a cada matrícula y semestre. Esta tabla también
permite indicar su prioridad y estado, utilizando valores como RECOMENDADO,
ASIGNADO, FINALIZADO o CANCELADO.

== 2.3 Información que se necesita generar

El procesamiento desarrollado busca transformar los datos
almacenados en información que permita reconocer necesidades concretas de los
estudiantes. Una de las primeras salidas necesarias es obtener una visión
conjunta de la situación de un alumno, combinando su escuela, curso,
asignatura, rendimiento y diagnóstico en un mismo resultado.

También es necesario identificar qué tipo de apoyo puede
corresponder según las condiciones observadas. Para esta primera versión se
definieron reglas simples y explícitas. Un promedio inferior a 5,0 puede
generar una recomendación de material educativo. Si el promedio es inferior a
4,0, se agrega además una tutoría. Un nivel bajo de apoyo en el hogar puede
justificar una mentoría, mientras que la combinación de nivel socioeconómico
bajo y acceso bajo a recursos puede generar una recomendación de apoyo tecnológico.

El sistema también debe poder recorrer varios estudiantes y
sus asignaturas para identificar situaciones de bajo rendimiento. Este
procesamiento permite, por ejemplo, determinar cuántas asignaturas presentan
dificultades dentro de una matrícula o consultar los apoyos que permanecen
recomendados o asignados durante un período.

Otra información relevante corresponde a la validación de
las asignaciones. Un apoyo académico asociado a una asignatura debe
corresponder al mismo nivel de curso de la matrícula del estudiante. Detectar
esta incompatibilidad permite identificar, por ejemplo, que un estudiante de
7.° básico no debería recibir una tutoría diseñada para Matemática de 1.° medio.

Estas necesidades de información dan origen a los bloques
PL/SQL desarrollados en el proyecto. El procesamiento debe generar información
relevante para el negocio mediante tipos de datos compuestos, cursores y
control de excepciones, por lo que cada bloque fue diseñado para representar
una necesidad concreta dentro de esta solución.

