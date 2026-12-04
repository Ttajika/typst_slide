// =============================================================
//  popup.typ : スライドの上に重ねて出す板（補足・追加情報）
// =============================================================
//
//  例：#popup(on: 1)[補足の説明]                  … 2 枚目だけ出す
//      #popup(from: 2, title: [例])[...]            … 3 枚目以降に出す
//      #popup(on: (1, 2), pos: top + right, width: 40%)[...]
//      #only(1, popup[...])                         … only と組み合わせてもよい
//
//  本文のレイアウトは動かさず，上に重ねて描く（place）．
//  ハンドアウト（handout: true）では本文を隠さないよう既定では描かない．
//
//  テーマで板のデザインを変えるには，テーマの辞書に
//    popup_theme: (body, title:, icon:, width:, accent:, fill:, stroke:) => content
//  を入れる（width は実寸か auto．fill / stroke は利用者の指定，なければ auto）．
//  影などの飾りも含めた板全体を返す．_with-shadow を使うと影を付けやすい．

#import "config.typ": _heading-info, _popup-style
#import "dynamic.typ": only, onlya, _sub

// 板 b を測って，その後ろに影（ずらした角丸の四角）を敷く．
//   over: 板の上に重ねるもの（size => content，size は板の大きさ）
//   under: 影と板のあいだに敷くもの（size => content）
#let _with-shadow(b, dx: 3pt, dy: 4pt, radius: 6pt, fill: black.transparentize(75%), over: none, under: none) = layout(region => {
  let s = measure(b, width: region.width)
  box(width: s.width, height: s.height, {
    if fill != none { place(dx: dx, dy: dy, rect(width: s.width, height: s.height, radius: radius, fill: fill)) }
    if under != none { place(under(s)) }
    b
    if over != none { place(top + left, over(s)) }
  })
})

// テーマに合わせた既定の板の色（背景が画像やパターンでも不透明な色を返す）
#let _popup-colors() = {
  let fg = if type(text.fill) == color { text.fill } else { black }
  let light-text = luma(fg).components().at(0) > 50%
  let bg = if type(page.fill) == color { page.fill } else if light-text { black } else { white }
  let dark-bg = luma(bg).components().at(0) < 50%
  let fill = if type(page.fill) != color and light-text {
    color.mix((fg, 8%), (black, 92%))
  } else if dark-bg { bg.lighten(10%) } else if luma(bg).components().at(0) > 85% { white } else { bg.lighten(40%) }
  (
    fill: fill,
    stroke: if dark-bg or light-text { fg.transparentize(70%) } else { fg.transparentize(80%) },
    shadow: black.transparentize(if dark-bg or light-text { 40% } else { 78% }),
  )
}

// 既定の板：左端に強調色の帯，見出しの帯（任意），影
#let default-popup(body, title: none, icon: none, width: auto, accent: blue, fill: auto, stroke: auto, inset: 12pt) = context {
  let c = _popup-colors()
  let fill = if fill == auto { c.fill } else { fill }
  let stroke = if stroke == auto { .8pt + c.stroke } else { stroke }
  let card = block(
    width: width,
    fill: fill,
    stroke: stroke,
    radius: 6pt,
    clip: true,
    spacing: 0pt,
    {
      place(left + top, rect(width: 4pt, height: 100%, fill: accent))
      if title != none or icon != none {
        block(
          width: 100%, spacing: 0pt,
          fill: accent.transparentize(85%),
          inset: (left: inset + 4pt, right: inset, y: .45em),
          align(left, text(weight: 700, fill: accent)[#if icon != none [#icon #h(.3em)]#title]),
        )
      }
      block(width: 100%, spacing: 0pt, inset: (left: inset + 4pt, right: inset, y: inset * .8), {
        set align(left)
        set par(first-line-indent: 0em)
        body
      })
    },
  )
  _with-shadow(card, fill: c.shadow)
}

// スライドの上に重ねる板
//   on      : 表示するサブスライド（整数か配列）．only と同じ番号
//   from    : この番号以降に表示（onlya と同じ）．on と from がどちらも none なら常に表示
//   title   : 見出し（省略可），icon: 見出しの前のアイコン（fa-icon("lightbulb") など）
//   pos, dx, dy : 置く場所（place と同じ）．既定は画面中央
//   width   : 幅（既定 70%）
//   fill, stroke, accent : 色を上書きしたいとき
//   style   : 板の描き方を個別に変えたいとき（popup_theme と同じ形の関数）．
//             auto ならテーマの popup_theme，なければ既定の板
//   dim     : true（または 30% などの割合）で後ろの本文を暗くする
//   handout : true にするとハンドアウトでも描く
#let popup(
  body,
  on: none,
  from: none,
  title: none,
  icon: none,
  pos: center + horizon,
  dx: 0pt,
  dy: 0pt,
  width: 70%,
  fill: auto,
  stroke: auto,
  accent: auto,
  style: auto,
  dim: false,
  handout: false,
) = {
  let it = context {
    if _sub.get() == -1 and not handout { return }
    let accent = if accent == auto { _heading-info.get().accent } else { accent }
    let style = if style == auto { _popup-style.get() } else { style }
    let style = if style == none { default-popup } else { style }

    // 背景を暗くする（dim: true のとき）．ページ全体を覆う
    if dim != false {
      let m = page.margin
      let (ml, mt) = if type(m) == dictionary { (m.at("left", default: 0pt), m.at("top", default: 0pt)) } else { (0pt, 0pt) }
      let a = if type(dim) == ratio { dim } else { 45% }
      place(top + left, dx: -ml, dy: -mt,
        rect(width: page.width, height: page.height, fill: black.transparentize(100% - a)))
    }

    place(pos, dx: dx, dy: dy, layout(region => {
      // 70% などの指定は，ここで本文の幅に対する実寸に直す
      let w = if width == auto { auto } else if type(width) == ratio { region.width * width } else if type(width) == relative { region.width * width.ratio + width.length } else { width }
      style(body, title: title, icon: icon, width: w, accent: accent, fill: fill, stroke: stroke)
    }))
  }
  if on != none { only(on, it) } else if from != none { onlya(from, it) } else { it }
}
