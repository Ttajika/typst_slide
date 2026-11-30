// =============================================================
//  config.typ : 既定のフォント・色・パッケージの設定
// =============================================================

// 使用パッケージ（バージョンはここで一元管理）
#import "@preview/cetz:0.5.3"
#import "@preview/fontawesome:0.6.2": *

// フォント（配列で複数指定すると，足りない字形を順に探す）
#let body-font = ("M PLUS 2",)
#let sans-font = ("M PLUS 2",)
#let math-font = "New Computer Modern Math"

// 色（テーマで上書きされる）
#let default-color = eastern.lighten(30%)
#let emph-color = white

// mode: "t" で薄く表示するときの透明度
#let fade-amount = 75%
