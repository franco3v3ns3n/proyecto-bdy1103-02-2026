= 1. Introducción

== 1.1 Descripción del proyecto y contexto de negocio

El proyecto se basa en el caso de una plataforma de apoyo educativo dirigida a estudiantes de escuelas públicas de un distrito con recursos limitados en África subsahariana. Su propósito es identificar necesidades académicas y sociales para generar recomendaciones de apoyo de acuerdo con la situación de cada estudiante.

La base de datos reúne información sobre escuelas, estudiantes, matrículas, asignaturas, rendimientos académicos y diagnósticos socioeconómicos. A partir de estos antecedentes, el sistema determina qué apoyos educativos corresponden a cada estudiante durante un período académico determinado.

En esta tercera etapa se desarrolla una solución basada en un modelo de datos no relacional de tipo documental, utilizando MongoDB para el almacenamiento de la información y Python para la manipulación de los datos y el procesamiento de las reglas de negocio.

== 1.2 Objetivo y alcance

El objetivo de esta etapa es diseñar e implementar un modelo de datos no relacional que permita gestionar la información académica y social de los estudiantes, realizar operaciones CRUD y generar recomendaciones de apoyo educativo.

La solución permite registrar, consultar, actualizar y eliminar información según las necesidades del negocio, aplicando validaciones que contribuyen a mantener la integridad de los datos.

El procesamiento de las recomendaciones se realiza para un año y semestre determinados. Según los antecedentes registrados, el sistema incorpora las recomendaciones faltantes, elimina aquellas que dejan de corresponder y conserva las que continúan siendo válidas. También permite consultar los resultados y obtener resúmenes por escuela, período y tipo de apoyo.

El alcance se limita a la gestión de información y generación de recomendaciones. No contempla la prestación efectiva de tutorías, la distribución física de recursos ni la administración de horarios.

== 1.3 Datos a procesar e información requerida

El sistema utiliza los antecedentes de las matrículas para identificar al estudiante, su escuela, curso y año académico. Los rendimientos académicos permiten conocer los promedios obtenidos en cada asignatura, mientras que los diagnósticos semestrales proporcionan información sobre el apoyo en el hogar, la situación socioeconómica y el acceso a recursos.

El catálogo de apoyos educativos contiene las alternativas disponibles: tutorías, materiales educativos, mentorías y apoyos tecnológicos.

A partir de esta información, el sistema determina las recomendaciones correspondientes a cada matrícula y semestre, almacena los resultados y permite consultarlos posteriormente.

== 1.4 Tecnologías utilizadas

La solución utiliza MongoDB como sistema gestor de bases de datos no relacionales, organizando la información mediante colecciones y documentos BSON.

La manipulación de los datos y la implementación de las reglas de negocio se desarrollan mediante Python, utilizando PyMongo como controlador de comunicación con MongoDB.

Asimismo, se utiliza Mongosh para realizar consultas directas sobre la base de datos y comprobar la información almacenada.
