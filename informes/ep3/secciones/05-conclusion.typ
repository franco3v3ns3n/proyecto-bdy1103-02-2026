= 5. Conclusión

== 5.1 Resumen

El desarrollo del proyecto permitió implementar una solución no relacional para gestionar los antecedentes académicos y sociales de los estudiantes y generar recomendaciones de apoyo educativo.

La utilización de MongoDB permitió organizar la información mediante un modelo documental que combina documentos embebidos y referencias entre colecciones. Esta estructura facilita la consulta conjunta de los antecedentes de cada matrícula y aprovecha la flexibilidad documental para representar distintos tipos de apoyo educativo.

Mediante Python y PyMongo se implementaron operaciones CRUD, filtros, proyecciones y validaciones de integridad, además de las reglas de negocio necesarias para generar y mantener actualizadas las recomendaciones.

Las pruebas realizadas permitieron comprobar el funcionamiento de las operaciones implementadas y la coherencia de los resultados obtenidos.

== 5.2 Impacto del proyecto en el negocio

La solución permite identificar las necesidades académicas y sociales de los estudiantes mediante criterios definidos, facilitando la generación de recomendaciones de apoyo educativo.

El procesamiento de los antecedentes disponibles produjo 1.852 recomendaciones correspondientes a los años académicos 2025 y 2026. La posibilidad de consultar estos resultados por escuela, período y tipo de apoyo proporciona información relevante para orientar la planificación y distribución de los recursos educativos.

Asimismo, el reprocesamiento permite mantener actualizadas las recomendaciones cuando cambian las condiciones académicas o sociales de los estudiantes, evitando duplicados y conservando los apoyos que continúan siendo necesarios.

== 5.3 Recomendaciones futuras

Como posibles mejoras y extensiones de la solución se propone:

- Incorporar validaciones de esquema en MongoDB para reforzar la integridad de los documentos.
- Implementar índices adicionales en los campos utilizados frecuentemente en las consultas, en caso de aumentar el volumen de información.
- Utilizar operaciones de agregación para generar resúmenes estadísticos directamente desde la base de datos.
- Incorporar transacciones para garantizar la consistencia del procesamiento ante posibles errores durante la escritura de recomendaciones.
- Extender el modelo para registrar la entrega efectiva de los apoyos educativos y evaluar posteriormente su impacto en el rendimiento académico de los estudiantes.

Estas mejoras permitirían ampliar las capacidades del sistema y adaptar la solución a necesidades futuras del negocio.
