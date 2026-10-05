= 7. Conclusión

== 7.1 Resumen

El proyecto permitió construir una base para procesar
información académica y de diagnóstico de estudiantes y utilizarla para
identificar necesidades de apoyo educativo. La solución integra datos de
matrícula, curso, asignaturas, rendimiento, condiciones de apoyo en el hogar,
nivel socioeconómico y acceso a recursos.

Sobre esta estructura se desarrollaron bloques PL/SQL que
utilizan RECORD, VARRAY, cursores explícitos, loops anidados y control de
excepciones. También se evaluó el uso de funciones, procedimientos y packages
como componentes que permiten reutilizar lógica, organizar procesos y facilitar
el mantenimiento.

Las reglas implementadas permiten distinguir distintos tipos
de necesidad. El material educativo se utiliza como refuerzo para promedios
inferiores a 5,0, mientras que la tutoría se incorpora cuando el promedio es
inferior a 4,0. La mentoría responde a un nivel bajo de apoyo en el hogar y el
apoyo tecnológico considera conjuntamente la situación socioeconómica y el
acceso a recursos.

== 7.2 Impacto del proyecto

El principal aporte de la solución es transformar datos
separados en información que pueda utilizarse para orientar decisiones sobre
apoyo educativo. Un promedio académico, por ejemplo, deja de ser solamente un
valor almacenado cuando se combina con reglas que permiten identificar una
necesidad de refuerzo y asociarla con una recomendación concreta.

El diagnóstico amplía este análisis al incorporar
condiciones que no dependen exclusivamente del rendimiento académico. Esto
permite considerar que dos estudiantes con resultados similares pueden
necesitar apoyos diferentes según su situación personal y su acceso a recursos.

El uso de PL/SQL permite que parte de este procesamiento
quede centralizado dentro de la base de datos. Las reglas pueden aplicarse de
forma consistente, las situaciones excepcionales pueden controlarse y las
incompatibilidades pueden detectarse mediante validaciones específicas.

== 7.3 Recomendaciones y mejoras futuras

La principal extensión propuesta es incorporar el análisis
de la evolución académica entre distintos períodos. La base ya conserva
información por año y semestre, pero las recomendaciones actuales utilizan
principalmente los datos del período que se está procesando. Comparar los
resultados presentes con períodos anteriores permitiría detectar mejoras,
estancamientos o deterioros y ajustar los apoyos según esa evolución.

También sería posible ampliar el seguimiento de los apoyos
para analizar sus resultados. Por ejemplo, se podría comparar el rendimiento de
un estudiante antes y después de una tutoría o de la entrega de material
educativo. Esto permitiría evaluar no solo qué apoyo fue recomendado, sino
también si produjo una mejora observable.

En etapas posteriores, la solución podría incorporar una gestión más completa de tutores, mentores, horarios y recursos educativos, además de apoyo personalizado e inteligencia artificial para adaptar recursos y estrategias de aprendizaje.

La estructura desarrollada permite ampliar el sistema a partir de la información histórica, los diagnósticos y las asignaciones ya almacenadas, incorporando nuevas reglas y formas de seguimiento en etapas posteriores.