= 5. Conclusión

== 5.1 Resumen

En esta segunda etapa del proyecto se desarrollaron unidades almacenadas PL/SQL para gestionar las recomendaciones de apoyo educativo a partir del rendimiento académico y los diagnósticos de los estudiantes. Se implementaron funciones para clasificar promedios y contabilizar recomendaciones, además de procedimientos para actualizar las asignaciones de un período y presentar un resumen de los resultados.

Estas operaciones se organizaron en un package que distingue componentes públicos y privados. También se incorporaron dos triggers sobre las asignaciones: uno para validar la correspondencia entre cursos y apoyos académicos, y otro para registrar las operaciones realizadas. Finalmente, se prepararon pruebas para comprobar las reglas de recomendación, el comportamiento de los procedimientos y las validaciones automáticas.

== 5.2 Impacto del proyecto

La implementación de las unidades PL/SQL permite automatizar la identificación y actualización de recomendaciones de apoyo educativo, utilizando criterios uniformes para evaluar el rendimiento académico y las condiciones de cada estudiante. Esto reduce la necesidad de revisar y modificar manualmente las asignaciones, facilita el procesamiento de distintos períodos y contribuye a mantener la información actualizada cuando cambian los antecedentes registrados.

La organización mediante un package favorece la reutilización y el mantenimiento del código, mientras que los triggers incorporan controles de integridad y registros de auditoría. En conjunto, estas funcionalidades proporcionan una base para consultar las necesidades de apoyo y orientar futuras decisiones educativas. Sin embargo, su impacto se limita al procesamiento y almacenamiento de recomendaciones, sin garantizar que los apoyos sean efectivamente entregados a los estudiantes.

== 5.3 Recomendaciones y mejoras futuras

Como mejora futura, se propone incorporar un seguimiento de los apoyos educativos recomendados, que permita registrar si fueron entregados y evaluar sus resultados. También sería útil ampliar el sistema para administrar la disponibilidad de tutores, mentores y recursos educativos, ya que actualmente solo se identifican las necesidades de apoyo, sin gestionar su ejecución.

Otra posibilidad es aprovechar la información histórica para comparar el rendimiento de los estudiantes entre distintos períodos y observar su evolución después de recibir apoyo. Asimismo, las reglas de recomendación podrían adaptarse a nuevos criterios académicos y necesidades educativas. Estas mejoras permitirían avanzar desde la generación de recomendaciones hacia una gestión más completa del apoyo estudiantil, aprovechando la estructura de datos y las unidades PL/SQL desarrolladas.
