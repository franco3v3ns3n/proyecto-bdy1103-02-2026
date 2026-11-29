#import "estilos/estilos.typ": informe, portada, cuerpo-principal
#show: informe

#let institucion = [Duoc UC]
#let carrera = [Ingeniería en Informática]
#let asignatura = [Taller de Base de Datos]
#let titulo-informe = [Desarrollo de Objetos PL/SQL para una Plataforma de Apoyo Educativo]
#let evaluacion = [Evaluación Parcial N.º 2]
#let caso-estudio = [Plataforma de Apoyo Educativo para Estudiantes de Escuelas Públicas]
#let integrantes = [
  Armando Alejandro Valenzuela Alarcón \
  Vicente Andrés Tapia Palma \
  Sebastián Andrés Sáez Quiroga \
  Franco Sebastián Evensen Molina
]
#let profesor = [Aldo Alberto Martínez Órdenes]
#let fecha = [Octubre de 2026]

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
  #include "secciones/02-funciones-y-procedimientos.typ"
  #include "secciones/03-packages.typ"
  #include "secciones/04-triggers.typ"
  #include "secciones/05-conclusion.typ"
]

#pagebreak()
#include "referencias/referencias.typ"

#pagebreak()
#include "anexos/anexos.typ"
