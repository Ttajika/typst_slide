// テーマ見本（解説書用）．テーマは --input theme=BlackBoard のように渡す
//   typst compile --root . --font-path fonts --input theme=Island docs/gallery.typ docs/themes/Island.pdf
#import "../lib.typ": *

#let themes = (
  default-theme: default-theme, BlackBoard: BlackBoard, Simple: Simple, Tropical: Tropical,
  StateTV: StateTV, Psychedelic: Psychedelic, Island: Island,
  Snowfall: Snowfall, Frost: Frost, Holiday: Holiday, Hatch: Hatch, Scroll: Scroll, Clay: Clay, Hiiro: Hiiro, Meiji: Meiji, Showa: Showa, Cyber: Cyber, Space: Space, Oshogatsu: Oshogatsu, Chocolate: Chocolate, Notebook: Notebook, Sakura: Sakura, Washi: Washi, Terracotta: Terracotta, Protest: Protest,
)

#show: project.with(
  title: "Slide Title",
  authors: ("Author 1", "Author 2"),
  institutions: ("Nihon University",),
  date: "2026",
  size: 24pt,
  header-outline: true,
  header-number: true,
  header-numbering_inf: 2,
  theme: themes.at(sys.inputs.at("theme", default: "BlackBoard")),
  progress-bar: true,
  section-slides: true,
)

= 導入

- 箇条書きの *強調* と _色付き_
  - 2 段目の箇条書き
+ 番号付きの箇条書き
+ もう一つ

= モデル

#definition(title: "均衡")[
  各プレイヤーの戦略が互いに最適反応になっている状態．
]
#theorem[
  $ F(x) = sum_(i=1)^n f_i (x) $ は凸である．
]

= 結果

#cols[
  #bbox(title: "まとめ")[結果のまとめを箱に入れる．]
][
  - 段組みも使える
  - 右の列
]
