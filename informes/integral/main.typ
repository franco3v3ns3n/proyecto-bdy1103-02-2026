#import "estilos/estilos.typ": informe-integral, portada, cuerpo-principal, abrir-parte, incluir-ajustada
#show: informe-integral

#set page(numbering: none)
#portada(
  [Duoc UC],
  [Ingeniería en Informática],
  [Taller de Base de Datos],
  [Diseño e implementación de una plataforma de apoyo educativo],
  [Informe integral del proyecto semestral],
  [Plataforma de Apoyo Educativo para Estudiantes de Escuelas Públicas],
  [
    Armando Alejandro Valenzuela Alarcón \
    Vicente Andrés Tapia Palma \
    Sebastián Andrés Sáez Quiroga \
    Franco Sebastián Evensen Molina
  ],
  [Aldo Alberto Martínez Órdenes],
  sys.inputs.at("fecha", default: "2 de diciembre de 2026"),
)
#pagebreak()

#set page(numbering: "1")
#counter(page).update(1)
#outline(title: [Índice general], depth: 3)
#pagebreak()

#include "secciones/00-introduccion-general.typ"
#pagebreak()

#abrir-parte([Evaluación Parcial 1], [Diseño y procesamiento de una base de datos para apoyo educativo])
#cuerpo-principal[
  #set heading(offset: 1, numbering: "I.1")
  #incluir-ajustada("/informes/ep1/secciones/01-introduccion.typ")
  #incluir-ajustada("/informes/ep1/secciones/02-contexto-y-datos.typ", titulo: "Contexto y datos")
  #incluir-ajustada("/informes/ep1/secciones/03-tipos-compuestos.typ", titulo: "Tipos compuestos")
  #incluir-ajustada("/informes/ep1/secciones/04-cursores.typ", titulo: "Cursores")
  #incluir-ajustada("/informes/ep1/secciones/05-excepciones.typ", titulo: "Excepciones")
  #incluir-ajustada("/informes/ep1/secciones/06-unidades-almacenadas.typ", titulo: "Unidades almacenadas")
  #incluir-ajustada("/informes/ep1/secciones/07-conclusion.typ")
]
#pagebreak()

#abrir-parte([Evaluación Parcial 2], [Desarrollo de objetos PL/SQL para una plataforma de apoyo educativo])
#cuerpo-principal[
  #set heading(offset: 1, numbering: "I.1")
  #incluir-ajustada("/informes/ep2/secciones/01-introduccion.typ")
  #incluir-ajustada("/informes/ep2/secciones/02-funciones-y-procedimientos.typ", titulo: "Funciones y procedimientos")
  #incluir-ajustada("/informes/ep2/secciones/03-packages.typ", titulo: "Packages")
  #incluir-ajustada("/informes/ep2/secciones/04-triggers.typ", titulo: "Triggers")
  #incluir-ajustada("/informes/ep2/secciones/05-conclusion.typ")
]
#pagebreak()

#abrir-parte([Evaluación Parcial 3], [Diseño e implementación de un modelo documental para una plataforma de apoyo educativo])
#cuerpo-principal[
  #set heading(offset: 1, numbering: "I.1")
  #include "../ep3/secciones/01-introduccion.typ"
  #include "../ep3/secciones/02-diferencias-bases-de-datos.typ"
  #incluir-ajustada("/informes/ep3/secciones/03-modelo-documental.typ")
  #include "../ep3/secciones/04-operaciones-crud.typ"
  #include "../ep3/secciones/05-conclusion.typ"
]
#pagebreak()

#include "secciones/01-conclusion-general.typ"
#pagebreak()
#include "referencias/referencias.typ"
#pagebreak()
#include "anexos/anexos.typ"
