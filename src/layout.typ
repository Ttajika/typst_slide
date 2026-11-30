// =============================================================
//  layout.typ : レイアウトの補助
// =============================================================

// 段組み：#cols[左][右]，#cols(columns: (2fr, 1fr))[図][説明]
#let cols(columns: auto, gutter: 1em, align: top, ..bodies) = {
  let bs = bodies.pos()
  let columns = if columns == auto { (1fr,) * bs.len() } else { columns }
  grid(columns: columns, column-gutter: gutter, align: align, ..bs)
}
