#import "estilos/estilos.typ": informe, portada, cuerpo-principal
#show: informe

#let institucion = [Duoc UC]
#let carrera = [Ingeniería en Informática]
#let asignatura = [Taller de Base de Datos]
#let titulo-informe = [Diseño e implementación de un modelo documental para una plataforma de apoyo educativo]
#let evaluacion = [Evaluación Parcial N.º 3]
#let caso-estudio = [Plataforma de Apoyo Educativo para Estudiantes de Escuelas Públicas]
#let integrantes = [
  Armando Alejandro Valenzuela Alarcón \
  Vicente Andrés Tapia Palma \
  Sebastián Andrés Sáez Quiroga \
  Franco Sebastián Evensen Molina
]
#let profesor = [Aldo Alberto Martínez Órdenes]
#let fecha = [1 de diciembre de 2026]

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
  #include "secciones/02-diferencias-bases-de-datos.typ"
  #include "secciones/03-modelo-documental.typ"
  #include "secciones/04-operaciones-crud.typ"
  #include "secciones/05-conclusion.typ"
]

#pagebreak()
#include "referencias/referencias.typ"

#pagebreak()
#include "anexos/anexos.typ"
