= 3. Tipos de datos compuestos: RECORD y VARRAY

== 3.1 Uso de RECORD

Un RECORD permite agrupar en una sola variable varios campos
que pueden tener distintos tipos de datos. En el proyecto se utiliza este tipo
compuesto para reunir la información necesaria para generar un reporte
individual de un estudiante.

El archivo BLOQUE\_1\_RECORD\_REPORTE\_ESTUDIANTE.sql define el
tipo t\_reporte\_estudiante, que contiene el identificador, nombres y apellidos
del estudiante, además de su escuela, curso, asignatura, promedio y los tres
niveles registrados en el diagnóstico. Los tipos de cada campo se obtienen
mediante %TYPE, utilizando como referencia las columnas correspondientes de las
tablas de la base de datos.

La información proviene de distintas entidades. El bloque
relaciona ESTUDIANTE, MATRICULA, ESCUELA, CURSO, RENDIMIENTO\_ACADEMICO,
ASIGNATURA y DIAGNOSTICO\_ESTUDIANTE, y almacena el resultado completo en una
sola variable llamada v\_reporte. Esto permite tratar como una unidad los
antecedentes académicos y de contexto necesarios para analizar la situación de
un estudiante.

Para demostrar su funcionamiento se utiliza al estudiante
con identificador 1001, correspondiente a Amina, durante el primer semestre de
2025 en Matemática de 6.° básico. El resultado permite presentar conjuntamente
su promedio y su diagnóstico, en lugar de trabajar cada valor como información
independiente.

El uso de RECORD simplifica la organización del bloque
porque evita declarar una variable separada para cada columna recuperada por la
consulta. También facilita la lectura del código, ya que los valores pueden
identificarse mediante expresiones como v\_reporte.promedio o v\_reporte.nivel\_apoyo\_hogar.
Su aporte en este proyecto se relaciona principalmente con una mejor
organización del procesamiento y no con afirmar que, por sí solo, reduzca el
tiempo de ejecución de las consultas.

== 3.2 Uso de VARRAY

Un VARRAY permite almacenar una colección ordenada de
elementos del mismo tipo y establece una cantidad máxima de posiciones. En el
proyecto se utiliza para reunir los distintos tipos de apoyo que pueden ser
recomendados a un estudiante después de analizar su rendimiento y diagnóstico.

El archivo BLOQUE\_2\_VARRAY\_APOYOS\_RECOMENDADOS.sql define
t\_lista\_apoyos como un VARRAY(4) de valores VARCHAR2(25). El tamaño máximo de
cuatro responde a los cuatro tipos de apoyo considerados en esta etapa:
material educativo, tutoría, mentoría y apoyo tecnológico.

El bloque obtiene el promedio de una asignatura junto con el
nivel de apoyo en el hogar, nivel socioeconómico y acceso a recursos. Luego
evalúa las reglas definidas para el proyecto. Cuando una condición se cumple,
se utiliza EXTEND para agregar una nueva posición al VARRAY y almacenar el
apoyo correspondiente.

Las reglas aplicadas son las siguientes:

- un promedio inferior a 5,0 agrega MATERIAL\_EDUCATIVO;
- un promedio inferior a 4,0 agrega además TUTORIA;
- un nivel de apoyo en el hogar BAJO agrega MENTORIA;
- un nivel socioeconómico BAJO junto con acceso a recursos BAJO agrega APOYO\_TECNOLOGICO.

Las dos primeras condiciones son independientes. Por esta
razón, un estudiante con promedio 3,8 recibe material educativo y tutoría,
mientras que un estudiante con promedio 4,7 recibe solamente material educativo
por rendimiento.

El mismo caso de Amina utilizado en el bloque anterior
permite mostrar el funcionamiento del VARRAY. En Matemática de 6.° básico
obtuvo un promedio de 3,8 y su diagnóstico del período registra apoyo en el
hogar bajo, nivel socioeconómico bajo y acceso a recursos bajo. Como cumple las
cuatro condiciones, el VARRAY contiene los cuatro tipos de apoyo disponibles.

Una vez terminada la evaluación, el bloque utiliza COUNT
para conocer cuántos elementos fueron almacenados y un ciclo FOR para
recorrerlos. Esto permite trabajar con una cantidad variable de recomendaciones
sin necesitar una variable independiente para cada posible resultado.

== 3.3 Aporte de los tipos compuestos al procesamiento

RECORD y VARRAY resuelven necesidades diferentes dentro del
proyecto. El primero agrupa *atributos distintos que describen una misma
situación*, mientras que el segundo agrupa *varios valores del mismo tipo
que forman una colección*.

En el reporte del estudiante, los datos académicos y de
diagnóstico tienen significados y tipos diferentes, por lo que RECORD permite
mantenerlos asociados dentro de una única estructura. En la recomendación de
apoyos, en cambio, puede existir una cantidad variable de resultados
pertenecientes a la misma categoría conceptual, por lo que un VARRAY resulta
apropiado para almacenarlos y recorrerlos.

El beneficio principal de ambos tipos compuestos es reducir
la dispersión de variables y representar la información de una forma más
cercana al problema que se está procesando. El RECORD representa una situación
completa del estudiante y el VARRAY representa el conjunto de apoyos derivados
de esa situación. De esta manera, los bloques son más fáciles de leer,
modificar y explicar, manteniendo agrupados los datos que tienen una relación
directa entre sí.

El uso de ambos tipos forma parte del procesamiento
requerido mediante bloques PL/SQL anónimos para generar información relevante a
partir de los datos del proyecto.

