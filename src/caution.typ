// =============================================================
//  caution.typ : スライド隅に置く注意書き・補足ボックス
// =============================================================
//
//  例：#caution-box[前回からの変更点：推定方法を修正]
//  既定の箱の色はテーマの背景色（page.fill）から自動で決める．背景が画像や
//  パターンで色でないテーマでは，文字色から明暗を判断して半透明の箱にする．
//  fill / stroke を指定すればそちらが優先される．
//
//  テーマで箱のデザインを変えるには，テーマの辞書に
//    caution_theme: (content, icon:, width:, accent:, fill:, stroke:) => content
//  を入れる（icon は利用者の指定．指定がなければ auto なので，テーマの好きな印を使う．
//  none なら印を出さない）．置く場所（pos / dx / dy）は caution-box 側で決める．

#import "config.typ": fa-icon, _heading-info, _caution-style

// 既定の箱：左上角にアイコンのバッジが張り出す角丸の箱
#let default-caution(content, icon: auto, width: auto, accent: blue, fill: auto, stroke: auto) = context {
  let icon = if icon == auto { fa-icon("clock-rotate-left") } else { icon }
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

  block(
    fill: box-fill,
    stroke: box-stroke,
    radius: 6pt,
    inset: (x: 8pt, y: 6pt),
    width: width,
    spacing: 0pt,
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
}

// スライドの隅に置く注意書き
//   pos, dx, dy : 置く場所（place と同じ）
//   width       : 幅（既定 auto）
//   icon        : 印．auto ならテーマの既定，none で消す
//   fill, stroke, accent : 色を上書きしたいとき
//   style       : 箱の描き方を個別に変えたいとき（caution_theme と同じ形の関数）
#let caution-box(
  content,
  pos: bottom + right,
  dx: -12pt, dy: 12pt,
  width: auto,
  icon: auto,
  fill: auto,
  stroke: auto,
  accent: auto,
  style: auto,
) = context {
  let accent = if accent == auto { _heading-info.get().accent } else { accent }
  let style = if style == auto { _caution-style.get() } else { style }
  let style = if style == none { default-caution } else { style }
  place(pos, dx: dx, dy: dy, layout(region => {
    let w = if width == auto { auto } else if type(width) == ratio { region.width * width } else if type(width) == relative { region.width * width.ratio + width.length } else { width }
    style(content, icon: icon, width: w, accent: accent, fill: fill, stroke: stroke)
  }))
}
