#set page(paper: "a4", flipped: true)

#heading(numbering: none)[Anexo A — Modelo documental] <anexo-modelo>

El diagrama muestra las seis colecciones de la plataforma. La matrícula agrupa los diagnósticos y rendimientos de `s1` y `s2`, que comparten la misma estructura.

#figure(
  image("../imagenes/modelo_documental.svg", width: 91%, alt: "Seis colecciones, referencias entre documentos y antecedentes semestrales embebidos en las matrículas."),
  caption: [Modelo documental de la plataforma de apoyo educativo],
)

#block[
  #set text(size: 9.5pt)
  *Leyenda.* Las flechas azules apuntan a la colección cuyo `_id` se referencia. Los recuadros verdes indican documentos o arreglos embebidos. El asterisco marca campos que pueden omitirse.
]

#set page(paper: "a4", flipped: false)

#heading(numbering: none)[Anexo B — Código fuente del proyecto]

#let incluir-codigo(nombre) = {
  heading(level: 2, numbering: none, outlined: false)[#nombre]
  raw(read("/mongodb/" + nombre), block: true, lang: "python")
}

#incluir-codigo("crud.py")
#pagebreak()
#incluir-codigo("recomendaciones.py")
#pagebreak()
#incluir-codigo("conexion.py")
