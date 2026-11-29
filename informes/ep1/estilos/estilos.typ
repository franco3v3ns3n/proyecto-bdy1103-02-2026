#let titulo-sin-numero(titulo) = {
  show regex("^[0-9]+(\\.[0-9]+)?\\.? "): ""
  titulo
}

#let cuerpo-principal(body) = {
  set par(spacing: 1.15em)
  body
}

#let portada(
  institucion,
  carrera,
  asignatura,
  titulo-informe,
  evaluacion,
  caso-estudio,
  integrantes,
  profesor,
  fecha,
) = {
  set par(justify: false)
  align(center)[
    #v(1.5cm)
    #text(size: 13pt, weight: "bold")[#institucion]
    #v(0.3cm)
    #carrera
    #v(0.2cm)
    #asignatura

    #v(3cm)
    #text(size: 18pt, weight: "bold")[#titulo-informe]
    #v(0.4cm)
    #text(size: 12pt)[#evaluacion]
    #v(0.4cm)
    #text(size: 12pt)[Caso de estudio: #caso-estudio]

    #v(3cm)
    *Integrantes:* #integrantes
    #v(0.5cm)
    *Profesor:* #profesor

    #v(2cm)
    #fecha
  ]
}

#let informe(body) = {
  set page(
    paper: "a4",
    margin: (top: 2.5cm, bottom: 2.5cm, left: 3cm, right: 2.5cm),
    numbering: "1",
    number-align: center + bottom,
  )
  set text(font: "Libertinus Serif", size: 11pt, lang: "es")
  set par(justify: true, leading: 0.75em, spacing: 0.8em)
  show list: set par(justify: false)
  set heading(numbering: "1.1")

  show heading.where(level: 1): set text(size: 16pt, weight: "bold")
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading: it => {
    if it.numbering == none {
      it
    } else {
      block(
        above: if it.level == 1 { 1.6em } else { 1.1em },
        below: if it.level == 1 { 0.8em } else { 1.0em },
      )[
        #context counter(heading).display(it.numbering)
        #h(0.5em)
        #titulo-sin-numero(it.body)
      ]
    }
  }

  show outline.entry: it => link(
    it.element.location(),
    it.indented(
      it.prefix(),
      [
        #titulo-sin-numero(it.body())
        #box(width: 1fr, it.fill)
        #it.page()
      ],
    ),
  )

  body
}
