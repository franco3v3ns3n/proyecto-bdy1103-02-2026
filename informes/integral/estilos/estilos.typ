#import "/informes/ep3/estilos/estilos.typ": portada, cuerpo-principal

#let informe-integral(body) = {
  set page(
    paper: "a4",
    margin: (top: 2.5cm, bottom: 2.5cm, left: 3cm, right: 2.5cm),
    number-align: center + bottom,
  )
  set text(font: "Libertinus Serif", size: 11pt, lang: "es")
  set par(justify: true, leading: 0.75em, spacing: 0.8em)
  show list: set par(justify: false)
  show heading.where(level: 1): set text(size: 16pt, weight: "bold")
  show heading.where(level: 2): set text(size: 16pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, weight: "bold")
  show heading.where(level: 4): set text(size: 11pt, weight: "bold")
  show heading: set text(hyphenate: false)
  show raw.where(block: true): set text(font: "DejaVu Sans Mono", size: 8.5pt)
  body
}

#let abrir-parte(nombre, subtitulo) = {
  v(4cm)
  align(center)[
    #show heading: set text(size: 18pt)
    #heading(numbering: numero => [Parte #numbering("I", numero) —])[#nombre]
    #text(size: 13pt)[#subtitulo]
  ]
  pagebreak()
}

#let incluir-ajustada(ruta, titulo: none) = {
  // Se ajustan solo los prefijos y rótulos de esta edición.
  let seccion = read(ruta).replace(
    regex("(?m)^(=+ )[0-9]+(\\.[0-9]+)*\\.? "),
    m => m.captures.first(),
  )
  if titulo != none {
    seccion = seccion.replace(regex("(?m)^= [^\\r\\n]+"), "= " + titulo, count: 1)
  }
  if ruta == "/informes/ep3/secciones/03-modelo-documental.typ" {
    seccion = seccion.replace("#link(<anexo-modelo>)[Anexo A]", "#link(<anexo-modelo>)[Anexo E]")
  }
  eval(seccion, mode: "markup")
}
