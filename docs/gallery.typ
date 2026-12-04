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

== 補足

- 本文の上に板を重ねて，追加の情報を出せる
- 板のデザインはテーマごとに違う

#popup(title: [補足：識別の仮定], width: 72%, dy: 1.4em)[
  操作変数は誤差項と無相関であると仮定する．\
  詳しくは *付録 A* を参照．
]
#caution-box(dy: -4pt)[前回からの変更点：推定方法を修正]
