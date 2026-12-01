// =============================================================
//  テーマ紹介カード（1 テーマ 1 ページ）
//  コンパイル（パッケージのフォルダで）:
//    typst compile --root . --font-path fonts docs/showcase.typ docs/showcase.pdf
//    typst compile --root . --font-path fonts --ppi 120 docs/showcase.typ "docs/showcase/{p}.png"
//  見本は docs/themes/*.pdf（gallery.typ から作る），拡大部分は docs/make_crops.py で作る
//    ページ: 1 タイトル / 3 本文 / 4 区切り / 5 定理 / 7 最後のスライド
// =============================================================

#import "theme-info.typ": theme-info

#let names = (
  "default-theme", "BlackBoard", "Simple", "Tropical", "StateTV", "Psychedelic", "Island",
  "Snowfall", "Frost", "Holiday", "Hatch", "Scroll", "Clay", "Hiiro", "Meiji", "Showa",
  "Cyber", "Space", "Oshogatsu", "Chocolate", "Notebook", "Sakura", "Washi", "Terracotta", "Protest",
)

// 拡大部分は docs/make_crops.py で docs/showcase/crops/ に切り出した PNG を使う
//（PDF の画像を切り抜くと表示位置がずれるため）

#let shot(name, page, width) = box(
  stroke: .5pt + luma(190),
  image("themes/" + name + ".pdf", page: page, width: width),
)

// 切り出した拡大画像
#let crop(name, kind, width) = box(stroke: .5pt + luma(190), image("showcase/crops/" + name + "-" + kind + ".png", width: width))

#set page(width: 32cm, height: 18cm, margin: 1cm, fill: rgb("f3f1ec"))
#set text(font: ("M PLUS 2",), lang: "ja", size: 11.5pt, fill: rgb("2a2a2a"))
#set par(justify: false, leading: .7em)
#show raw: set text(font: "DejaVu Sans Mono", size: 11pt)

#for (k, name) in names.enumerate() {
  if k > 0 { pagebreak() }
  let info = theme-info.at(name)
  let left-w = 17.5cm
  grid(
    columns: (left-w, 1fr),
    column-gutter: .9cm,
    {
      shot(name, 1, left-w)
      v(.35cm)
      let w = (left-w - .6cm) / 3
      grid(columns: (w,) * 3, column-gutter: .3cm, shot(name, 3, w), shot(name, 5, w), shot(name, 4, w))
    },
    {
      text(9pt, fill: luma(130))[zemi-slides テーマ #(k + 1) / #names.len()]
      v(.1cm)
      text(30pt, weight: 700, name)
      v(-.2cm)
      box(fill: white, inset: (x: 6pt, y: 3pt), radius: 3pt, raw("theme: " + name))
      v(.35cm)
      info.desc
      v(.3cm)
      text(10pt, weight: 700, fill: luma(90))[スライド番号]
      v(.1cm)
      crop(name, "number", 5.4cm)
      v(.25cm)
      text(10pt, weight: 700, fill: luma(90))[進捗表示]
      linebreak()
      text(11pt, info.progress)
      v(.1cm)
      crop(name, "progress", if name in ("Hatch", "Showa") { 5.4cm } else { 11.6cm })
    },
  )
}
