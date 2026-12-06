// 新機能（popup・caution-box）の見本（解説書用）．テーマは --input theme=BlackBoard のように渡す
//   typst compile --root . --font-path fonts --input theme=Island docs/gallery-extra.typ docs/themes-extra/Island.pdf
//   ページ: 1 タイトル / 2 板と注意書き
#import "../lib.typ": *

#let themes = (
  default-theme: default-theme, BlackBoard: BlackBoard, Simple: Simple, Tropical: Tropical,
  StateTV: StateTV, Psychedelic: Psychedelic, Island: Island,
  Snowfall: Snowfall, Frost: Frost, Holiday: Holiday, Hatch: Hatch, Scroll: Scroll, Clay: Clay, Hiiro: Hiiro, Meiji: Meiji, Showa: Showa, Cyber: Cyber, Space: Space, Oshogatsu: Oshogatsu, Chocolate: Chocolate, Notebook: Notebook, Sakura: Sakura, Washi: Washi, Terracotta: Terracotta, Protest: Protest,
)

#show: project.with(
  title: "Slide Title",
  size: 24pt,
  theme: themes.at(sys.inputs.at("theme", default: "BlackBoard")),
)

== 補足

- 本文の上に板を重ねて，追加の情報を出せる
- 板のデザインはテーマごとに違う

#popup(title: [補足：識別の仮定], width: 72%, dy: 1.4em)[
  操作変数は誤差項と無相関であると仮定する．\
  詳しくは *付録 A* を参照．
]
#caution-box(dy: -4pt)[前回からの変更点：推定方法を修正]
