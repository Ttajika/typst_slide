// =============================================================
//  config.typ : 既定のフォント・色・パッケージの設定
// =============================================================

// 使用パッケージ（バージョンはここで一元管理）
#import "@preview/cetz:0.5.3"
#import "@preview/fontawesome:0.6.2": *

// フォント（配列で複数指定すると，足りない字形を順に探す）
// M PLUS 2 には全角の「，」「．」「；」が無いので，後ろの和文フォントで補う
// （手元に無いフォントは警告が出るだけで読み飛ばされる）
#let cjk-fallback = ("Hiragino Sans", "Noto Sans JP")
#let body-font = ("M PLUS 2", ..cjk-fallback)
#let sans-font = ("M PLUS 2", ..cjk-fallback)
#let math-font = "New Computer Modern Math"

// 色（テーマで上書きされる）
#let default-color = eastern.lighten(30%)
#let emph-color = white

// mode: "t" で薄く表示するときの透明度
#let fade-amount = 75%

// 今描いているスライド見出しのレベルと強調色（ヘッダーでレベル別に描き分けるのに使う）
#let _heading-info = state("zemi-heading-info", (level: 1, accent: default-color))

// テーマの板（popup）の描き方．none なら既定の板
#let _popup-style = state("zemi-popup-style", none)

// テーマの隅の注意書き（caution-box）の描き方．none なら既定の箱
#let _caution-style = state("zemi-caution-style", none)
