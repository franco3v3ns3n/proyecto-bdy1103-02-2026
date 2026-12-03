= Referencias consolidadas

#set par(justify: false, spacing: 1.5em, hanging-indent: 1.2em)

#let fichas(ruta) = {
  let texto = read(ruta).replace("\r\n", "\n")
  texto.split("\n\n").map(p => p.trim()).filter(p => p != "" and not p.starts-with("#"))
}

#let material-ep1 = {
  let lineas = read("/informes/ep1/referencias/referencias.typ").split("\n")
  lineas.find(linea => linea.starts-with("+ Material de clases")).trim().slice(2)
}
#let fuentes-ep2 = fichas("/informes/ep2/referencias/referencias.typ")
#let fuentes-ep3 = fichas("/informes/ep3/referencias/referencias.typ")

// La ficha del caso de estudio en EP2 también cubre la referencia de EP1.
#for ficha in (fuentes-ep2.first(), material-ep1) + fuentes-ep2.slice(1) + fuentes-ep3 {
  [#eval(ficha, mode: "markup")#parbreak()]
}
