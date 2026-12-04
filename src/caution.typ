// =============================================================
//  caution.typ : スライド隅に置く注意書き・補足ボックス
// =============================================================
//
//  例：#caution-box[前回からの変更点：推定方法を修正]
//  色はテーマの背景色（page.fill）から自動で決める．背景が画像やパターンで
//  色でないテーマでは，文字色から明暗を判断して半透明の箱にする．
//  fill / stroke を指定すればそちらが優先される．

#import "config.typ": fa-icon

#let caution-box(
  content,
  pos: bottom + right,
  dx: -12pt, dy: 12pt,
  width: auto,
  icon: fa-icon("clock-rotate-left"),
  fill: auto,
  stroke: auto,
) = context {
  // 基準となる背景色・バッジ色・アイコン色を決める
  let (bg, auto-fill, auto-stroke, badge, icon-fill) = if type(page.fill) == color {
    let bg = page.fill
    if luma(bg).components().at(0) > 85% {
      // 白に近い背景では lighten が効かないので暗くする方向で作る
      (bg, bg.darken(4%), 0.8pt + bg.darken(25%), bg.darken(25%), bg.darken(65%))
    } else {
      (bg, bg.lighten(12%), 0.8pt + bg.lighten(45%), bg.lighten(45%), bg.darken(30%))
    }
  } else {
    // 背景が画像・パターン等（BlackBoard など）のときは文字色から明暗を判断し，
    // 半透明の箱にする
    let fg = if type(text.fill) == color { text.fill } else { black }
    let light-text = luma(fg).components().at(0) > 50%
    let bg = if light-text { black } else { white }
    (bg, bg.transparentize(35%), 0.8pt + fg.transparentize(55%), fg.transparentize(15%), bg)
  }
  let box-fill   = if fill == auto { auto-fill } else { fill }
  let box-stroke = if stroke == auto { auto-stroke } else { stroke }

  place(pos, dx: dx, dy: dy,
    block(
      fill: box-fill,
      stroke: box-stroke,
      radius: 6pt,
      inset: (x: 8pt, y: 6pt),
      width: width,
    )[
      // 左上角に張り出すアイコンバッジ
      // place の基準は inset の内側なので，inset 分＋はみ出し分を負で指定
      #if icon != none {
        place(top + left, dx: -8pt - 6pt, dy: -6pt - 6pt,
          box(
            fill: badge,
            radius: 50%,
            inset: 3pt,
          )[#text(size: 0.7em, fill: icon-fill)[#icon]]
        )
      }
      #set align(left)
      #set text(size: 0.85em)
      #content
    ]
  )
}
