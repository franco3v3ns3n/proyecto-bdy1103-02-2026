#import "estilos/estilos.typ": informe, portada, cuerpo-principal
#show: informe

#let institucion = [Duoc UC]
#let carrera = [Ingeniería en Informática]
#let asignatura = [Taller de Base de Datos]
#let titulo-informe = [Diseño y Procesamiento de una Base de Datos para Apoyo Educativo]
#let evaluacion = [Evaluación Parcial N.º 1]
#let caso-estudio = [Plataforma de Apoyo Educativo para Estudiantes de Escuelas Públicas]
#let integrantes = [
  Armando Alejandro Valenzuela Alarcón \
  Vicente Andrés Tapia Palma \
  Sebastián Andrés Sáez Quiroga \
  Franco Sebastián Evensen Molina
]
#let profesor = [Aldo Alberto Martínez Órdenes]
#let fecha = [21 de septiembre de 2026]

#set page(numbering: none)
#portada(
  institucion,
  carrera,
  asignatura,
  titulo-informe,
  evaluacion,
  caso-estudio,
  integrantes,
  profesor,
  fecha,
)
#pagebreak()

#set page(numbering: "1")
#counter(page).update(1)
#outline(title: [Índice], depth: 2)
#pagebreak()

#cuerpo-principal[
  #include "secciones/01-introduccion.typ"
  #include "secciones/02-contexto-y-datos.typ"
  #include "secciones/03-tipos-compuestos.typ"
  #include "secciones/04-cursores.typ"
  #include "secciones/05-excepciones.typ"
  #include "secciones/06-unidades-almacenadas.typ"
  #include "secciones/07-conclusion.typ"
]

#pagebreak()
#include "referencias/referencias.typ"

#pagebreak()
#include "anexos/anexos.typ"
