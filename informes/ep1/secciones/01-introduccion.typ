= 1. Introducción

== 1.1 Descripción del proyecto

El proyecto se basa en el caso de estudio *“Plataforma de
Apoyo Educativo para Estudiantes de Escuelas Públicas”*, situado en un
distrito escolar de una región desfavorecida del África subsahariana. El caso
plantea problemas de bajo rendimiento académico, falta de apoyo educativo en el
hogar y desigualdad en el acceso a recursos. Como respuesta, se propone una
plataforma capaz de ofrecer tutorías, recursos educativos adicionales,
mentorías, seguimiento del progreso y apoyo personalizado según las necesidades
de cada estudiante.

A partir de este contexto, se diseñó una base de datos
orientada al registro y procesamiento de información académica y de
diagnóstico. La solución considera estudiantes, escuelas, cursos, asignaturas,
matrículas, rendimiento académico, diagnósticos y apoyos educativos. Sobre
estos datos se desarrollan bloques PL/SQL que permiten obtener información
relevante y detectar situaciones en las que un estudiante puede necesitar apoyo
adicional.

En esta primera etapa, el foco no está en implementar toda
la plataforma descrita en el caso, sino en construir una base para el
procesamiento de información educativa.

== 1.2 Objetivo del proyecto

El objetivo del proyecto es *procesar información
académica y de diagnóstico de los estudiantes para identificar necesidades
educativas y apoyar la recomendación de distintos tipos de apoyo*.

Para esto se utilizan datos como el promedio obtenido por
asignatura, el nivel de apoyo disponible en el hogar, la situación
socioeconómica y el nivel de acceso a recursos. A partir de estos antecedentes,
la solución puede recomendar material educativo, tutorías, mentoría o apoyo
tecnológico según reglas definidas para el proyecto.

PL/SQL se utiliza para implementar este procesamiento
mediante tipos de datos compuestos, cursores, ciclos, control de excepciones y
unidades almacenadas. Estos elementos permiten transformar los datos
registrados en información que puede servir como apoyo para la toma de
decisiones educativas.

== 1.3 Alcance

El alcance de esta primera etapa incluye el registro de
estudiantes y su trayectoria académica mediante matrículas asociadas a una
escuela, curso y año. También se almacenan los resultados académicos por
asignatura y semestre, junto con diagnósticos relacionados con apoyo en el
hogar, situación socioeconómica y acceso a recursos.

A partir de esta información se desarrollaron reglas de
recomendación de apoyo. Un promedio inferior a 5,0 genera una recomendación de
material educativo, mientras que un promedio inferior a 4,0 agrega además una
tutoría. Un nivel bajo de apoyo en el hogar puede dar origen a una
recomendación de mentoría, y la combinación de un nivel socioeconómico bajo con
un acceso bajo a recursos puede justificar apoyo tecnológico.

La base permite conservar información de distintos años y
semestres, por lo que existe la posibilidad de analizar la evolución académica
de un estudiante. Sin embargo, en esta primera versión las recomendaciones se
generan principalmente a partir de los datos del período que se está
procesando. La comparación automática con períodos anteriores queda planteada
como una mejora futura para detectar tendencias de mejora, estancamiento o
deterioro académico.

El proyecto tampoco busca administrar todos los componentes
operativos de la plataforma. Quedan fuera del alcance actual la gestión de
tutores y horarios, la administración detallada de una biblioteca de recursos,
la asignación de mentores específicos, la gestión de financiamiento y la
incorporación de inteligencia artificial. Aunque el caso menciona el uso futuro
de IA para personalizar recursos y estrategias, esta funcionalidad no forma
parte de la solución implementada en esta etapa.

Para organizar los datos académicos se adoptó una estructura
simplificada de cursos desde 1.° básico hasta 4.° medio, con dos semestres por
año y una escala de calificaciones de 1,0 a 7,0. Esta estructura corresponde a
una decisión de modelamiento utilizada para desarrollar el prototipo y no
pretende representar de forma general el sistema educativo de los países del
África subsahariana.

== 1.4 Tecnologías utilizadas

La solución fue desarrollada sobre *Oracle Database*,
utilizando *SQL* para la creación de tablas, restricciones y carga de
datos, y *PL/SQL* para el procesamiento de la información.

Los bloques desarrollados utilizan los contenidos trabajados
durante la asignatura: RECORD, VARRAY, cursores explícitos con y sin
parámetros, ciclos anidados, excepciones predefinidas y definidas por el
usuario, funciones, procedimientos almacenados y packages. Los scripts fueron
organizados en doce archivos, desde el bloque 0 de creación de tablas e
inserción de datos hasta el bloque 11 correspondiente al package de apoyos
educativos.

La ejecución y prueba de los scripts se realizó en el
entorno de Oracle utilizado durante el desarrollo del proyecto, permitiendo
comprobar tanto los resultados de los bloques PL/SQL como las restricciones y
reglas incorporadas a la base de datos.

