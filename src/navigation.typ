// =============================================================
//  navigation.typ : 目次・スライド番号・ボタン・付録
// =============================================================

#import "config.typ": sans-font, default-color
#import "dynamic.typ": slide-counter

// ---- 付録 ------------------------------------------------------

#let _app-label = <zemi-appendix>

// 付録の開始位置（なければ none）．context の中で呼ぶ
#let _appendix-loc() = {
  let q = query(_app-label)
  if q.len() > 0 { q.first().location() } else { none }
}

// 本編のスライド数（付録がなければ全体）．context の中で呼ぶ
#let _main-end() = {
  let a = _appendix-loc()
  if a == none { slide-counter.final().first() } else { slide-counter.at(a).first() }
}

// 今いる場所が付録か．context の中で呼ぶ
#let _in-appendix() = {
  let a = _appendix-loc()
  a != none and slide-counter.get().first() > slide-counter.at(a).first()
}

// これ以降を付録にする：#show: appendix
//   付録のスライドは番号の「全体」に数えず，見出し番号は A, B, … になる
#let appendix(body) = {
  [#metadata("appendix")#_app-label]
  counter(heading).update(0)
  set heading(numbering: "A.1.")
  body
}

// 節（level 1 の見出し）の一覧．part: "main" | "appendix" | "all" | auto（今いる側）
#let _sections(part: auto) = {
  let sel = heading.where(level: 1, outlined: true)
  let a = _appendix-loc()
  let part = if part == auto { if _in-appendix() { "appendix" } else { "main" } } else { part }
  if a == none or part == "all" { query(sel) } else if part == "main" { query(sel.before(a)) } else {
    query(sel.after(a))
  }
}

// ---- スライド番号 -------------------------------------------------

// スライド番号を表示．label を渡すとそのスライドの番号
#let showslidenumber(label: none) = context {
  if label == none or label == "" {
    slide-counter.get().first()
  } else {
    let target = if type(label) == str { std.label(label) } else { label }
    slide-counter.at(target).first() + 1
  }
}

// ---- 目次 -------------------------------------------------------

// 目次スライド用（level 1 の見出しとスライド番号）
//   appendix: true にすると付録の節も（区切って）載せる
#let slide-outline(n_columns: 1, size: none, appendix: false) = context {
  let size = if size == none { text.size } else { size }
  set text(font: sans-font, weight: 400, size: size)
  set par(first-line-indent: 0em)
  let entry(h) = {
    link(h.location(), h.body)
    box(width: 1fr, repeat[.])
    str(slide-counter.at(h.location()).first() + 1)
    linebreak()
  }
  columns(n_columns, {
    for h in _sections(part: "main") { entry(h) }
    if appendix and _appendix-loc() != none {
      v(.4em)
      text(weight: 700)[Appendix]
      linebreak()
      for x in _sections(part: "appendix") { h(1em); entry(x) }
    }
  })
}

// ヘッダーに出す節の一覧（current 番目を枠で囲む）．context の中で呼ぶ
#let heading-outline(color: default-color, current-headings: 0) = {
  let hs = _sections()
  if hs.len() == 0 { return }
  set text(font: sans-font, fill: color, size: 8pt)
  grid(
    columns: (1fr,) * hs.len(),
    ..hs.enumerate().map(((i, h)) => align(center, link(h.location(), if i + 1 == current-headings {
      box(stroke: .5pt + color, outset: 1pt, text(weight: 700, h.body))
    } else {
      text(weight: 400, h.body)
    }))),
  )
}

// ---- ボタン -----------------------------------------------------

// ボタンの見た目（テーマが project で設定する）
#let _button-style = state("zemi-button", none)

// 既定のボタン：強調色の地に，枠のタイトルと同じ文字色
#let _default-button(body, color, tcolor) = box(
  fill: color,
  radius: 8pt,
  inset: (x: .5em, y: .3em),
  baseline: .3em,
  text(size: .8em, weight: 700, fill: tcolor, body),
)

// ラベル付きのスライドへ飛ぶボタン．
//   色を指定しなければテーマのデザインになる（fill / stroke を指定すると旧来の形）
#let button(label, body, width: auto, height: auto, stroke: auto, fill: auto) = link(label, context {
  let style = _button-style.get()
  if style == none or stroke != auto or fill != auto {
    box(
      stroke: 1.5pt + if stroke == auto { gradient.conic(..color.map.rainbow) } else { stroke },
      radius: 10pt,
      fill: if fill == auto { eastern } else { fill },
      width: width,
      height: height,
      inset: 0.3em,
      baseline: 5pt,
      align(center, text(size: 0.8em, fill: white, weight: 700, body)),
    )
  } else {
    style(body)
  }
})

// 付録などから元のスライドへ戻るボタン
#let return-button(label, body: [戻る], ..args) = button(label, [#sym.arrow.l #body], ..args)
