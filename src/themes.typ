// =============================================================
//  themes.typ : テーマ
// =============================================================
//
//  テーマは次のキーを持つ辞書．
//    slide_theme  : (title, now:, end:, color:, tcolor:, current-headings:, outline:) => ヘッダー
//    title_theme  : (title:, title_notes:, authors:, institutions:, date:, color:, tcolor:, ..) => タイトル
//    page_theme   : (footer:, body) => ページ全体の設定
//    default-color: 強調色（箇条書きの記号，枠の色など）
//    emph-color   : 枠のタイトル文字の色
//    box-fill     : （省略可）定理などの枠の本文の背景色
//    progress-inset: （省略可）進捗バーの位置 (x:, bottom:)
//    progress_theme: （省略可）進捗の描き方 (ratio, accent) => content
//    accent-color : （省略可）区切りスライド・進捗バーの色（なければ default-color）
//    section_theme: （省略可）節の区切りスライド (it, color) => content
//    button_theme : （省略可）ボタン (body, color, tcolor) => content
//  新しいテーマを作るときは，下の _header / _title-slide を組み合わせると簡単です．

#import "navigation.typ": heading-outline, _sections, _appendix-loc
#import "config.typ": fa-icon, cjk-fallback, _heading-info
#import "dynamic.typ": slide-counter
#import "popup.typ": _with-shadow

#let _bleed = 20pt   // 左マージン分．線を画面の端まで伸ばすのに使う

// ---- 隅の注意書き（caution-box）の共通部品 ----------------------------
// auto なら既定値 d
#let _or(v, d) = if v == auto { d } else { v }
// 印（任意）＋本文．size は本文の文字の大きさ
#let _ct(content, mark, ink: none, size: .8em, gap: .3em) = {
  set align(left)
  set par(first-line-indent: 0em)
  set text(size: size)
  set text(fill: ink) if ink != none
  if mark != none [#mark#h(gap)]
  content
}
// icon（auto / none / 中身）から印を決める
#let _ct-mark(icon, d) = if icon == auto { d } else { icon }

// ---- 板（popup）の共通部品 ----------------------------------------
// 見出し（任意）＋本文．各テーマの板の中身に使う
//   ink: 本文の色, head: 見出しの色, head-fmt: 見出しの描き方（t => content）
//   rule: 見出しの下の線の stroke（none なら引かない）
#let _pp-text(body, title, icon, ink: none, head: none, head-fmt: none, rule: none, gap: .55em) = {
  set align(left)
  set par(first-line-indent: 0em)
  set text(fill: ink) if ink != none
  // 太字はテーマの強調色だと板の上で読めないことがあるので，見出しの色にそろえる
  let hc = if head != none { head } else { ink }
  show strong: set text(fill: hc) if hc != none
  if title != none or icon != none {
    let t = [#if icon != none [#icon #h(.3em)]#title]
    block(spacing: gap, if head-fmt != none { head-fmt(t) } else { { let c = if head != none { head } else { ink }; if c != none { text(weight: 700, fill: c, t) } else { text(weight: 700, t) } } })
    if rule != none { block(spacing: gap + .1em, line(length: 100%, stroke: rule)) }
  }
  body
}

// ---- 共通部品 ------------------------------------------------

// ヘッダー：上にアウトライン，その下にタイトルと番号，最後に横線
//   title-fmt: タイトルの描き方, number-fmt: 番号の描き方, rule: 線の stroke

// レベル 1 の見出し（節の始まり）のタイトルの左に付ける印
//   mark: auto  → 強調色の丸
//         color → その色の丸
//         (accent) => content → 好きな印
//         none  → 付けない
#let _level-mark(mark) = context {
  let info = _heading-info.get()
  if mark == none or info.level != 1 { return }
  if type(mark) == function { mark(info.accent) } else {
    let c = if type(mark) == color { mark } else { info.accent }
    box(baseline: -.14em, circle(radius: .22em, fill: c))
    h(.35em)
  }
}

#let _header(
  title,
  now: 0,
  end: 0,
  outline: false,
  outline-color: black,
  current-headings: 0,
  title-fmt: t => t,
  number-fmt: (now, end) => [#now/#end],
  rule: 4pt + black,   // 線の stroke，または () => content（好きな飾り線）
  badge: none,   // 線の右端に重ねて描くもの (now, end) => content
  rule2: none,   // 2 本目の細い線（二重線にしたいとき）
  top: 8pt,      // ヘッダー上端の余白
  mark: auto,    // レベル 1 の見出しに付ける印（_level-mark を参照）
  mark-inside: false,  // true: 印を title-fmt の内側に入れる（タイトルを帯で囲むテーマ用）
) = {
  set text(size: 23pt, weight: 700)
  set par(first-line-indent: 0em)
  block(width: 100%, inset: (top: top), spacing: 0pt, {
    if outline { block(height: 16pt, spacing: 4pt, heading-outline(color: outline-color, current-headings: current-headings)) } else { v(20pt) }
    block(spacing: 8pt, inset: (left: 0pt), {
      if title in (none, []) { hide[あ] } else if mark-inside { title-fmt[#_level-mark(mark)#title] } else { _level-mark(mark); title-fmt(title) }
      h(1fr)
      number-fmt(now, end)
    })
    v(10pt)
    if type(rule) == function { place(dx: -_bleed, rule()) } else {
      place(dx: -_bleed, line(length: 100% + 2 * _bleed, stroke: rule))
    }
    if rule2 != none { place(dx: -_bleed, dy: 6pt, line(length: 100% + 2 * _bleed, stroke: rule2)) }
    if badge != none { place(right, dx: -4pt, dy: -0.85cm, badge(now, end)) }
  })
  v(1.4em)
}

// タイトルスライド
#let _title-slide(
  title: "",
  title_notes: none,
  authors: (),
  institutions: (),
  date: "",
  title-fmt: t => t,
  name-size: .8em,
  date-size: .6em,
  top: 3em,
) = {
  v(top)
  align(center, {
    set text(weight: 700, 2em)
    title-fmt(title)
    if title_notes != none { footnote(title_notes) }
  })
  v(1.5em)
  pad(x: 2em, grid(
    columns: (1fr,) * calc.max(1, calc.min(3, authors.len())),
    gutter: 1em,
    ..authors.map(a => align(center, text(weight: 700, name-size, a))),
    ..institutions.map(i => align(center, text(weight: 700, name-size, i))),
  ))
  align(center, text(size: date-size, date))
}

// タイトルスライドに渡す引数だけを取り出す
#let _underlined(color, width: 4pt) = t => box(stroke: (bottom: width + color), outset: (bottom: .5em), text(fill: color, t))
#let _title-args(args) = args.named().pairs().filter(((k, v)) => k in ("title", "title_notes", "authors", "institutions", "date")).to-dict()

// 再現性のある疑似乱数列（0〜1 の n 個）
#let _rand(n, seed: 7) = {
  let x = seed
  let out = ()
  for _ in range(n) {
    x = calc.rem(x * 1103515245 + 12345, 2147483648)
    out.push(x / 2147483648)
  }
  out
}

// ---- Default -------------------------------------------------

#let default-header_slide(title, now: 0, end: 0, color: eastern, tcolor: white, current-headings: 0, outline: false) = {
  let c = color.darken(10%)
  _header(
    title,
    now: now,
    end: end,
    outline: outline,
    outline-color: color,
    current-headings: current-headings,
    title-fmt: t => text(size: 1.1em, fill: color.darken(30%), t),
    number-fmt: (now, end) => none,
    // 右端の丸の中に「今 / 全体」
    badge: (now, end) => {
      let d = 1.7cm
      set text(size: 0.6em, fill: c)
      box(width: d, height: d, {
        place(circle(radius: d / 2, stroke: 4pt + c, fill: white))
        place(line(start: (28%, 72%), end: (72%, 28%), stroke: 3pt + c))
        place(top + left, dx: 4pt, dy: 9pt, box(width: d / 2, align(center, [#now])))
        place(bottom + right, dx: -4pt, dy: -9pt, box(width: d / 2, align(center, [#end])))
      })
    },
    rule: 4pt + c,
  )
}

#let default-title_slide(color: eastern, tcolor: white, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => box(fill: color, outset: 15pt, radius: 10pt, text(fill: tcolor, t)),
  name-size: 1em,
  date-size: 1.2em,
)

#let default-page-setter(footer: none, body) = {
  set page(fill: white, footer: footer)
  body
}

// 進捗：動画のシークバー風（つまみ付き）
#let _df-progress(r, accent) = layout(size => {
  let W = size.width - 40pt
  let y = size.height - 10pt
  place(dx: 20pt, dy: y, rect(width: W, height: 4pt, radius: 2pt, fill: accent.transparentize(80%)))
  place(dx: 20pt, dy: y, rect(width: W * r, height: 4pt, radius: 2pt, fill: accent))
  place(dx: 20pt + W * r - 6pt, dy: y - 4pt, circle(radius: 6pt, fill: white, stroke: 2.5pt + accent.darken(10%)))
})
#let default-theme = (
  slide_theme: default-header_slide,
  title_theme: default-title_slide,
  page_theme: default-page-setter,
  default-color: eastern.lighten(30%),
  emph-color: white,
  progress_theme: _df-progress,
)

// ---- BlackBoard ----------------------------------------------

#let _bb-board = rgb("24443a")      // 黒板の深緑
#let _bb-chalk = rgb("f2f1e8")      // 白チョーク
#let _bb-yellow = rgb("f3e37c")     // 黄チョーク
#let _bb-frame = 8pt                // 木の枠の見えている幅＋すき間

// 手で引いたような揺れのあるチョークの線
#let _chalk-line(width: 900pt, seed: 1, color: _bb-chalk, thickness: 2.5pt, amp: 1.3pt, step: 18pt) = {
  let n = int(width / step)
  let r = _rand(n + 1, seed: seed)
  let y(i) = (r.at(i) - .5) * 2 * amp
  let st = (paint: color.transparentize(20%), thickness: thickness, cap: "round", join: "round")
  curve(stroke: st, curve.move((0pt, y(0))), ..range(1, n + 1).map(i => curve.line((i * step, y(i)))))
}
// 2 本重ねてかすれた感じにする
#let _chalk-rule(width: 900pt, seed: 1, color: _bb-chalk, thickness: 2.5pt) = {
  place(_chalk-line(width: width, seed: seed, color: color, thickness: thickness))
  place(dy: .8pt, _chalk-line(width: width, seed: seed + 50, color: color.transparentize(40%), thickness: thickness * .6))
}

#let BB-header_slide(title, now: 0, end: 0, color: _bb-yellow, tcolor: _bb-board, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _bb-yellow,
  current-headings: current-headings,
  top: 13pt,
  title-fmt: t => text(size: 1.2em, fill: _bb-chalk, t),
  number-fmt: (now, end) => text(size: .7em, fill: _bb-chalk.transparentize(20%))[#now/#end],
  // 木の枠（内側 8pt）の内側だけに線を引く
  rule: () => place(dx: _bb-frame, dy: -6pt, box(
    width: 100% + _bleed + 15pt - 2 * _bb-frame,
    height: 12pt,
    clip: true,
    place(dy: 6pt, _chalk-rule(seed: 5)),
  )),
)

#let BB-title_slide(color: _bb-yellow, tcolor: _bb-board, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 10pt,
    text(fill: _bb-yellow, t),
    box(width: 70%, height: 8pt, clip: true, place(dy: 3pt, _chalk-rule(width: 600pt, seed: 9, color: _bb-yellow, thickness: 3pt))),
    box(width: 55%, height: 8pt, clip: true, place(dy: 3pt, _chalk-rule(width: 600pt, seed: 21, color: _bb-yellow, thickness: 2pt))),
  ),
  top: 1.5em,
)

// ---- 木の枠 ----
#let _wood = (base: rgb("7a4826"), light: rgb("a0683a"), dark: rgb("4a2812"))

// 木目入りの板（w × h，dir: "h" なら横長の板）
#let _plank(w, h, dir: "h", seed: 1) = {
  let horizontal = dir == "h"
  let (long, short) = if horizontal { (w, h) } else { (h, w) }
  let angle = if horizontal { 90deg } else { 0deg }
  box(width: w, height: h, clip: true, {
    // 地：板の断面方向に明→暗で丸みを出す
    place(rect(width: w, height: h, stroke: none, fill: gradient.linear(
      _wood.light, _wood.base, _wood.base, _wood.dark, angle: angle,
    )))
    // 木目
    let lines = 7
    let r = _rand(lines * 40, seed: seed)
    for k in range(lines) {
      let pos = (k + .5) / lines * short
      let step = 24pt
      let n = int(long / step) + 2
      let off(i) = (r.at(k * 40 + calc.rem(i, 40)) - .5) * 1.6pt
      let pts = range(n).map(i => {
        let along = i * step
        let across = pos + off(i) + calc.sin(i * 25deg + k * 1rad) * .8pt
        if horizontal { (along, across) } else { (across, along) }
      })
      place(curve(
        stroke: (paint: _wood.dark.transparentize(55% + calc.rem(k, 3) * 12%), thickness: .4pt + calc.rem(k, 2) * .3pt),
        curve.move(pts.first()),
        ..pts.slice(1).map(p => curve.line(p)),
      ))
    }
  })
}

// 背景：チョークのかすれ，木の枠，粉受けとチョーク・黒板消し
#let _bb-background = block(width: 100%, height: 100%, align(top + left, layout(size => {
  let (W, H) = (size.width, size.height)
  let f = 8pt          // 枠の太さ
  let tray = 9pt       // 粉受けの高さ

  // かすれ（消し残し）
  let r = _rand(3 * 10, seed: 42)
  for i in range(10) {
    let rad = 40pt + r.at(3 * i + 2) * 90pt
    place(dx: r.at(3 * i) * W - rad, dy: r.at(3 * i + 1) * H - rad, ellipse(
      width: 2.6 * rad,
      height: 1.4 * rad,
      fill: gradient.radial(white.transparentize(97%), white.transparentize(100%)),
    ))
  }

  // 枠が黒板に落とす影（上と左を濃く）
  let shade = black.transparentize(55%)
  place(dx: f, dy: f, rect(width: W - 2 * f, height: 6pt, fill: gradient.linear(shade, black.transparentize(100%), angle: 90deg)))
  place(dx: f, dy: f, rect(width: 6pt, height: H - 2 * f, fill: gradient.linear(shade, black.transparentize(100%))))

  // 粉受け（枠の下辺の上に載せる）
  let ty = H - f - tray
  place(dx: f, dy: ty - 5pt, rect(width: W - 2 * f, height: 5pt, fill: gradient.linear(black.transparentize(100%), black.transparentize(65%), angle: 90deg)))
  place(dx: f, dy: ty, _plank(W - 2 * f, tray, seed: 77))
  place(dx: f, dy: ty, line(length: W - 2 * f, stroke: .8pt + _wood.light.lighten(25%)))
  let stick(c, w) = rect(width: w, height: 5pt, radius: 2.5pt, fill: gradient.linear(c, c.darken(15%), angle: 90deg))
  place(dx: 90pt, dy: ty - 4pt, stick(white, 30pt))
  place(dx: 128pt, dy: ty - 4pt, stick(_bb-yellow, 22pt))
  place(dx: 156pt, dy: ty - 4pt, stick(rgb("f4a6b8"), 18pt))
  place(dx: W - 160pt, dy: ty - 10pt, stack(
    rect(width: 46pt, height: 6pt, fill: gradient.linear(rgb("4a5f92"), rgb("2f3f66"), angle: 90deg), radius: (top: 2pt)),
    rect(width: 46pt, height: 4pt, fill: rgb("d6d6d6")),
  ))

  // 枠：上下の板は端から端まで，左右の板はその間にはめ込む
  place(_plank(W, f, seed: 1))
  place(dy: H - f, _plank(W, f, seed: 2))
  place(dy: f, _plank(f, H - 2 * f, dir: "v", seed: 3))
  place(dx: W - f, dy: f, _plank(f, H - 2 * f, dir: "v", seed: 4))
  // 継ぎ目
  let seam = .6pt + _wood.dark.darken(30%)
  for (x, y) in ((0pt, f), (W - f, f), (0pt, H - f), (W - f, H - f)) {
    place(dx: x, dy: y, line(length: f, stroke: seam))
  }
  // 外側のハイライトと内側の影
  place(rect(width: W, height: H, fill: none, stroke: .8pt + _wood.light.lighten(30%)))
  place(dx: f, dy: f, rect(width: W - 2 * f, height: H - 2 * f, fill: none, stroke: 1pt + _wood.dark.darken(40%)))
})))

// 進捗：ヘッダーの節一覧の下を黄チョークで塗り，先端にチョークを置く
//   節一覧は同じ幅の列に並ぶので，今いる節の列まで塗り，
//   その列の中は節の中でどこまで進んだか（ページの割合）で塗る
#let _bb-progress(r, accent) = layout(size => {
  let x0 = 20pt                          // ページの左マージン（節一覧の左端）
  let full = size.width - 20pt - 15pt    // 節一覧の幅（左右マージンを除く）
  let hs = _sections(part: "main")
  let cur = here().page()
  let a = _appendix-loc()
  let last = if a == none { counter(page).final().first() } else { a.page() }
  let starts = hs.map(h => h.location().page())
  let n = calc.max(1, hs.len())
  let filled = if hs.len() == 0 { r } else {
    let i = starts.filter(p => p <= cur).len() - 1
    if i < 0 { 0 } else {
      let s0 = starts.at(i)
      let s1 = if i + 1 < starts.len() { starts.at(i + 1) } else { last + 1 }
      (i + (cur - s0 + 1) / calc.max(1, s1 - s0)) / n
    }
  }
  let len = full * filled
  let y = 28.5pt   // 節一覧の文字のすぐ下
  // かすれた塗り：揺れのある太い線を 2 本重ねる
  place(dx: x0, dy: y - 5pt, box(width: len, height: 10pt, clip: true, {
    for (k, dy) in ((0, 3pt), (1, 7pt)) {
      place(dy: dy, _chalk-line(width: full + 20pt, seed: 30 + k, color: _bb-yellow.transparentize(60%), thickness: 4pt, amp: .8pt, step: 14pt))
    }
  }))
  // 先端のチョーク
  if len > 0pt {
    place(dx: x0 + len - 5pt, dy: y - 6pt, rotate(-25deg, origin: left + horizon, rect(
      width: 18pt,
      height: 5pt,
      radius: 2.5pt,
      fill: gradient.linear(_bb-yellow, _bb-yellow.darken(12%), angle: 90deg),
    )))
  }
})

#let BB-page-setter(footer: none, body) = {
  set page(
    fill: gradient.radial(rgb("2d5446"), _bb-board, rgb("1b352c"), center: (45%, 40%), radius: 100%),
    background: _bb-background,
    margin: (bottom: 48pt),
    footer-descent: 6pt,    // フッターを粉受けより上に
    footer: text(10pt, fill: _bb-chalk, footer),
  )
  set text(fill: _bb-chalk)
  body
}

// 板：黒板にマグネットで留めた紙
#let _bb-popup(body, title: none, icon: none, width: auto, accent: _bb-yellow, fill: auto, stroke: auto) = {
  let paper = if fill == auto { rgb("fbf8ee") } else { fill }
  let ink = rgb("2f2a24")
  let card = block(
    width: width, fill: paper, stroke: if stroke == auto { none } else { stroke },
    radius: 1.5pt, spacing: 0pt, inset: (x: 16pt, top: 18pt, bottom: 13pt),
    {
      set align(left)
      set par(first-line-indent: 0em)
      set text(fill: ink)
      show strong: set text(fill: _bb-board)
      show emph: set text(fill: rgb("b0503a"))
      if title != none or icon != none {
        block(spacing: .55em, text(weight: 700, fill: _bb-board)[#if icon != none [#icon #h(.3em)]#title])
        block(spacing: .6em, line(length: 100%, stroke: (paint: _bb-board.transparentize(60%), thickness: .8pt, dash: (4pt, 2pt))))
      }
      body
    },
  )
  // 上端中央の丸いマグネット
  let magnet = s => place(dx: s.width / 2 - 8pt, dy: -7pt, {
    place(dx: 1.5pt, dy: 2.5pt, circle(radius: 8pt, fill: black.transparentize(65%)))
    circle(radius: 8pt, fill: gradient.radial(rgb("ff8a7a"), rgb("d63c2f"), rgb("9e2219"), center: (35%, 30%)))
  })
  rotate(-1.2deg, reflow: true, _with-shadow(card, dx: 2pt, dy: 5pt, radius: 1.5pt, fill: black.transparentize(50%), over: magnet))
}

// 隅の注意書き：黒板の隅に黄チョークで書いて，手書きの四角で囲んだ走り書き
#let _bb-caution(content, icon: auto, width: auto, accent: _bb-yellow, fill: auto, stroke: auto) = {
  let mark = if icon == auto { text(weight: 700)[※] } else if icon == none { none } else { icon }
  let body = box(width: width, inset: (x: 10pt, y: 7pt), {
    set align(left)
    set text(size: .8em, fill: if fill == auto { _bb-yellow } else { fill })
    if mark != none [#mark #h(.25em)]
    content
  })
  // 測った大きさに合わせて，角で少しはみ出す揺れた線を 4 本（2 回なぞる）
  layout(region => {
    let s = measure(body, width: region.width)
    let paint = if stroke == auto { _bb-yellow } else { stroke.paint }
    // (x0, y0) から (x1, y1) まで，途中を少し揺らした線
    let wobbly(p0, p1, seed, t) = {
      let n = 8
      let r = _rand(n + 1, seed: seed)
      let pts = range(n + 1).map(i => {
        let f = i / n
        let (x, y) = (p0.at(0) + (p1.at(0) - p0.at(0)) * f, p0.at(1) + (p1.at(1) - p0.at(1)) * f)
        let d = (r.at(i) - .5) * 1.4pt
        if p0.at(1) == p1.at(1) { (x, y + d) } else { (x + d, y) }
      })
      place(curve(stroke: (paint: paint.transparentize(t), thickness: 1.5pt, cap: "round", join: "round"),
        curve.move(pts.first()), ..pts.slice(1).map(q => curve.line(q))))
    }
    let (w, h, o) = (s.width, s.height, 3pt)
    box(width: w, height: h, {
      place(body)
      for (k, (dx, dy, t)) in ((0pt, 0pt, 15%), (1pt, -.8pt, 60%)).enumerate() {
        let sd = 11 + 20 * k
        wobbly((-o + dx, dy), (w + o + dx, dy), sd, t)                       // 上
        wobbly((-o + dx, h + dy), (w + o * .5 + dx, h + dy), sd + 1, t)     // 下
        wobbly((dx, -o + dy), (dx, h + o + dy), sd + 2, t)                   // 左
        wobbly((w + dx, -o * .5 + dy), (w + dx, h + o + dy), sd + 3, t)     // 右
      }
    })
  })
}

#let BlackBoard = (
  caution_theme: _bb-caution,
  popup_theme: _bb-popup,
  slide_theme: BB-header_slide,
  title_theme: BB-title_slide,
  page_theme: BB-page-setter,
  default-color: _bb-yellow,
  emph-color: _bb-board,
  progress_theme: _bb-progress,   // 節一覧の下を黄チョークで塗っていく
  button_theme: (body, color, tcolor) => box(
    fill: white.transparentize(92%),
    stroke: (paint: _bb-yellow.transparentize(10%), thickness: 1.6pt, cap: "round", dash: (6pt, 1.5pt)),
    radius: 4pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: _bb-yellow)[#body],
  ),
)

// ---- Simple --------------------------------------------------

#let Simple-header_slide(title, now: 0, end: 0, color: yellow, tcolor: eastern, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: color,
  current-headings: current-headings,
  title-fmt: t => text(size: 1.2em, t),
  number-fmt: (now, end) => text(size: .7em)[#now/#end],
  rule: 4pt + tcolor.lighten(80%),
)



#let Simple-title_slide(color: gray, tcolor: white, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: _underlined(color, width: 8pt),
  top: 0em,
)

#let Simple-page-setter(footer: none, body) = {
  set page(fill: white, footer: text(10pt, footer))
  set text(fill: black)
  body
}

// 進捗：細い線の上に節ごとの点．通った節は塗りつぶし
#let _sm-progress(r, accent) = layout(size => {
  let W = size.width - 40pt
  let y = size.height - 8pt
  let a = _appendix-loc()
  let last = if a == none { counter(page).final().first() } else { a.page() }
  let pos(pg) = (pg - 1) / calc.max(1, last - 1)
  place(dx: 20pt, dy: y, line(length: W, stroke: .8pt + gray))
  place(dx: 20pt, dy: y, line(length: W * r, stroke: 1.5pt + accent))
  for h in _sections(part: "main") {
    let q = pos(h.location().page())
    let done = q <= r
    place(dx: 20pt + W * q - 3.5pt, dy: y - 3.5pt, circle(radius: 3.5pt, fill: if done { accent } else { white }, stroke: 1pt + if done { accent } else { gray }))
  }
})
// 板：細い黒枠だけの素っ気ない板
#let _sm-popup(body, title: none, icon: none, width: auto, accent: black, fill: auto, stroke: auto) = {
  let card = block(width: width, fill: if fill == auto { white } else { fill },
    stroke: if stroke == auto { 1pt + black } else { stroke }, spacing: 0pt, inset: (x: 14pt, y: 12pt),
    _pp-text(body, title, icon, rule: .5pt + black))
  _with-shadow(card, dx: 4pt, dy: 4pt, radius: 0pt, fill: black.transparentize(85%))
}

#let _sm-caution(content, icon: auto, width: auto, accent: black, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, none), stroke: _or(stroke, (left: 2pt + black)), inset: (left: 7pt, right: 4pt, y: 3pt),
  _ct(content, _ct-mark(icon, text(weight: 700)[Note:]), ink: black.lighten(25%)))

#let Simple = (
  caution_theme: _sm-caution,
  popup_theme: _sm-popup,
  slide_theme: Simple-header_slide,
  title_theme: Simple-title_slide,
  page_theme: Simple-page-setter,
  default-color: gray.darken(30%),
  emph-color: white,
  progress_theme: _sm-progress,
)

// ---- Tropical ------------------------------------------------

#let Tropical-header_slide(title, now: 0, end: 0, color: red, tcolor: yellow, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: gradient.linear(yellow, red, angle: 0deg),
  current-headings: current-headings,
  mark: white,
  mark-inside: true,
  title-fmt: t => box(
    fill: gradient.linear(red, red.darken(10%), angle: 90deg),
    outset: (bottom: 10pt, left: 20pt, top: 5pt, right: 10pt),
    radius: (left: 5pt, top-right: 20pt),
    text(size: 1.2em, fill: white, t),
  ),
  number-fmt: (now, end) => text(size: .7em, fill: white)[#now/#end],
  rule: 4pt + red.darken(10%),
)

#let Tropical-title_slide(color: red, tcolor: yellow, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => text(fill: blue.lighten(70%), t),
)

#let Tropical-page-setter(footer: none, body) = {
  set page(fill: red.darken(30%), footer: text(10pt, footer))
  set text(fill: yellow.lighten(70%))
  body
}

// 進捗：導火線が燃えていき，右端に爆弾
#let _tr-progress(r, accent) = layout(size => {
  let W = size.width - 60pt
  let y = size.height - 9pt
  let x = 20pt + W * r
  // 燃え残りの縄（点線）と燃えかす
  place(dx: x, dy: y, line(length: W * (1 - r), stroke: (paint: rgb("e9c46a"), thickness: 2pt, dash: "densely-dashed")))
  place(dx: 20pt, dy: y, line(length: W * r, stroke: (paint: black.transparentize(70%), thickness: 1pt, dash: "loosely-dotted")))
  if r < 1 {
    // 火花と爆弾
    place(dx: x - 6pt, dy: y - 13pt, text(14pt, fill: gradient.linear(yellow, orange, angle: 90deg), fa-icon("fire", solid: true)))
    place(dx: 20pt + W + 2pt, dy: y - 13pt, text(15pt, fill: black.lighten(15%), fa-icon("bomb", solid: true)))
  } else {
    // 最後のスライドで爆発！
    let burst(R, n: 16, seed: 9, fill: red, stroke: none) = {
      let rr = _rand(2 * n, seed: seed)
      polygon(fill: fill, stroke: stroke, ..range(2 * n).map(i => {
        let rad = if calc.even(i) { R * (0.85 + rr.at(i) * .3) } else { R * (0.45 + rr.at(i) * .15) }
        let t = i * 180deg / n
        (R + rad * calc.cos(t), R + rad * calc.sin(t))
      }))
    }
    let R = 72pt
    let cx = size.width - 95pt
    let cy = size.height - 75pt
    for (f, c, sd, st) in (
      (1.0, rgb("fff3b0"), 9, 2.5pt + rgb("3a0000")),
      (0.8, rgb("ff7b00"), 21, none),
      (0.58, rgb("ffd60a"), 33, none),
    ) {
      place(dx: cx - R * f, dy: cy - R * f, burst(R * f, seed: sd, fill: c, stroke: st))
    }
    // 飛び散る破片
    let rr = _rand(24, seed: 77)
    for i in range(8) {
      let t = rr.at(3 * i) * 360deg
      let d = R * (1.15 + rr.at(3 * i + 1) * .35)
      place(dx: cx + d * calc.cos(t) - 3pt, dy: cy + d * calc.sin(t) - 3pt, circle(radius: 2pt + rr.at(3 * i + 2) * 3pt, fill: rgb("ffd60a"), stroke: 1pt + rgb("3a0000")))
    }
  }
})
// 板：黄色から赤の帯に白抜きの見出し，大きな角丸
#let _tr-popup(body, title: none, icon: none, width: auto, accent: red, fill: auto, stroke: auto) = {
  let has-head = title != none or icon != none
  let card = block(width: width, fill: if fill == auto { rgb("fffbea") } else { fill },
    stroke: if stroke == auto { none } else { stroke }, radius: (top-left: 4pt, rest: 18pt), clip: true, spacing: 0pt, {
      block(width: 100%, spacing: 0pt, fill: gradient.linear(yellow, rgb("ff8c1a"), red),
        inset: (x: 14pt, y: if has-head { .45em } else { 3pt }),
        if has-head { align(left, text(weight: 700, fill: white)[#if icon != none [#icon #h(.3em)]#title]) })
      block(width: 100%, spacing: 0pt, inset: (x: 14pt, top: 10pt, bottom: 14pt),
        _pp-text(body, none, none, ink: red.darken(45%)))
    })
  _with-shadow(card, dx: 4pt, dy: 5pt, radius: (top-left: 4pt, rest: 18pt), fill: black.transparentize(55%))
}

#let _tr-caution(content, icon: auto, width: auto, accent: red, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, yellow.lighten(40%)), stroke: _or(stroke, 1.5pt + red.darken(30%)), radius: 12pt, inset: (x: 10pt, y: 5pt),
  _ct(content, _ct-mark(icon, text(fill: gradient.linear(orange, red, angle: 90deg), fa-icon("fire", solid: true))), ink: red.darken(40%)))

#let Tropical = (
  caution_theme: _tr-caution,
  popup_theme: _tr-popup,
  slide_theme: Tropical-header_slide,
  title_theme: Tropical-title_slide,
  page_theme: Tropical-page-setter,
  default-color: red.darken(50%),
  emph-color: yellow.lighten(50%),
  accent-color: yellow.lighten(50%),
  progress_theme: _tr-progress,
  button_theme: (body, color, tcolor) => box(
    fill: yellow.lighten(40%),
    stroke: 1.5pt + red.darken(30%),
    radius: 6pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: red.darken(30%))[#body],
  ),
)


// ---- StateTV（国営放送風：濃い赤に金） ---------------------------

#let _st-red = rgb("b5121b")
#let _st-gold = rgb("ffcc33")
#let _st-cream = rgb("fff4d6")

#let StateTV-header_slide(title, now: 0, end: 0, color: _st-gold, tcolor: _st-red, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _st-gold,
  current-headings: current-headings,
  title-fmt: t => text(size: 1.2em, fill: _st-gold, [★ #t]),
  number-fmt: (now, end) => box(
    fill: _st-gold,
    inset: (x: 8pt, y: 4pt),
    radius: 2pt,
    text(size: .6em, fill: _st-red)[#now / #end],
  ),
  rule: 4pt + _st-gold,
  rule2: 1.5pt + _st-gold,
)

#let StateTV-title_slide(color: _st-gold, tcolor: _st-red, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => {
    set text(fill: _st-gold)
    let rule(w) = line(length: 75%, stroke: w + _st-gold)
    stack(
      spacing: 5pt,
      text(.9em, tracking: .4em)[★★★],
      v(4pt),
      rule(3pt),
      rule(1pt),
      pad(y: 12pt, t),
      rule(1pt),
      rule(3pt),
    )
  },
  top: 0em,
)

#let StateTV-page-setter(footer: none, body) = {
  set page(
    fill: gradient.radial(_st-red.lighten(8%), _st-red.darken(40%), center: (50%, 35%), radius: 90%),
    footer: text(10pt, fill: _st-gold, footer),
  )
  set text(fill: _st-cream)
  body
}

// 進捗：千里馬（天馬）が下端を駆け抜け，走った後に金の帯が伸びる
#let _st-progress(r, accent) = layout(size => {
  let W = size.width
  let y = size.height - 7pt
  place(dy: y, line(length: W, stroke: 1pt + _st-gold.transparentize(50%)))
  place(dy: y - 2pt, rect(width: W * r, height: 4pt, stroke: none, fill: gradient.linear(_st-gold.transparentize(70%), _st-gold)))
  let x = calc.max(0pt, W * r - 18pt)
  // 疾走の流線
  for (k, (dy, len)) in ((-14pt, 14pt), (-9pt, 20pt), (-4pt, 12pt)).enumerate() {
    place(dx: x - len - 3pt, dy: y + dy, line(length: len, stroke: (paint: _st-gold.transparentize(30% + k * 15%), thickness: 1.4pt, cap: "round")))
  }
  place(dx: x, dy: y - 20pt, text(19pt, fill: _st-gold, fa-icon("horse", solid: true)))
})

// 板：速報テロップ風．赤い見出しの帯に金文字，金の枠
#let _st-popup(body, title: none, icon: none, width: auto, accent: _st-gold, fill: auto, stroke: auto) = {
  let card = block(width: width, fill: if fill == auto { _st-cream } else { fill },
    stroke: if stroke == auto { 2pt + _st-gold } else { stroke }, spacing: 0pt, {
      block(width: 100%, spacing: 0pt, fill: gradient.linear(_st-red, _st-red.darken(25%), angle: 90deg), inset: (x: 12pt, y: .4em),
        align(left, text(weight: 700, fill: _st-gold)[★ #h(.2em)#if icon != none [#icon #h(.3em)]#if title != none { title } else [お知らせ]]))
      block(width: 100%, spacing: 0pt, inset: (x: 14pt, y: 11pt), _pp-text(body, none, none, ink: _st-red.darken(55%)))
    })
  _with-shadow(card, dx: 4pt, dy: 4pt, radius: 0pt, fill: black.transparentize(45%))
}

// 速報テロップ：金の「速報」札に続けてクリームの文字
#let _st-caution(content, icon: auto, width: auto, accent: _st-gold, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, _st-red.darken(25%)), stroke: _or(stroke, 1.5pt + _st-gold), inset: (left: 3pt, right: 10pt, y: 3pt),
  _ct(content, _ct-mark(icon, box(fill: _st-gold, inset: (x: 5pt, y: 2pt), text(size: .9em, weight: 700, fill: _st-red)[速報])), ink: _st-cream, gap: .5em))

#let StateTV = (
  caution_theme: _st-caution,
  popup_theme: _st-popup,
  slide_theme: StateTV-header_slide,
  title_theme: StateTV-title_slide,
  page_theme: StateTV-page-setter,
  default-color: _st-gold,
  emph-color: _st-red.darken(20%),
  progress_theme: _st-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _st-gold,
    stroke: 1.5pt + _st-gold.darken(25%),
    radius: 2pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: _st-red)[★ #body],
  ),
)


// ---- Psychedelic（極彩色） ----------------------------------------

#let _ps-rainbow = gradient.linear(..std.color.map.rainbow)
#let _ps-pink = rgb("ff2bd6")
#let _ps-bg = gradient.linear(rgb("1a0033"), rgb("2b0059"), rgb("00113d"), angle: 30deg)

#let Psychedelic-header_slide(title, now: 0, end: 0, color: _ps-pink, tcolor: white, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: rgb("7df9ff"),
  current-headings: current-headings,
  title-fmt: t => box(text(size: 1.2em, fill: _ps-rainbow, t)),
  number-fmt: (now, end) => box(
    fill: gradient.linear(rgb("ff2bd6"), rgb("ffe600"), rgb("00f0ff")),
    inset: (x: 8pt, y: 4pt),
    radius: 20pt,
    text(size: .6em, fill: black)[#now / #end],
  ),
  rule: 4pt + _ps-rainbow,
  rule2: 2pt + gradient.linear(..std.color.map.rainbow.rev()),
)

#let Psychedelic-title_slide(color: _ps-pink, tcolor: white, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => {
    let bar(w, g) = line(length: 80%, stroke: w + g)
    let dots = ("ff2bd6", "ff8a00", "ffe600", "39ff14", "00f0ff", "7a5cff").map(c => circle(radius: 6pt, fill: rgb(c)))
    stack(
      spacing: 5pt,
      stack(dir: ltr, spacing: 10pt, ..dots),
      v(6pt),
      bar(6pt, _ps-rainbow),
      bar(2pt, gradient.linear(..std.color.map.rainbow.rev())),
      pad(y: 12pt, box(text(size: 1.2em, fill: _ps-rainbow, t))),
      bar(2pt, gradient.linear(..std.color.map.rainbow.rev())),
      bar(6pt, _ps-rainbow),
    )
  },
  top: 0em,
)

#let Psychedelic-page-setter(footer: none, body) = {
  set page(fill: _ps-bg, footer: text(10pt, fill: rgb("7df9ff"), footer))
  set text(fill: rgb("f8f0ff"))
  body
}

// 進捗：虹の尾を引いてロケットが飛ぶ
#let _ps-progress(r, accent) = layout(size => {
  let W = size.width - 40pt
  let y = size.height - 10pt
  place(dx: 20pt, dy: y, line(length: W, stroke: 1pt + white.transparentize(85%)))
  place(dx: 20pt, dy: y - 2pt, box(width: W * r, height: 5pt, clip: true, rect(width: W, height: 5pt, radius: 2.5pt, fill: gradient.linear(..std.color.map.rainbow))))
  place(dx: 20pt + W * r - 4pt, dy: y - 9pt, rotate(45deg, text(14pt, fill: white, fa-icon("rocket", solid: true))))
})
// 板：虹色の太い縁取りに，深い紫の中身
#let _ps-popup(body, title: none, icon: none, width: auto, accent: _ps-pink, fill: auto, stroke: auto) = {
  let inner = block(width: 100%, spacing: 0pt, radius: 12pt, fill: if fill == auto { rgb("1d0640") } else { fill },
    inset: (x: 15pt, y: 12pt),
    _pp-text(body, title, icon, ink: white, head-fmt: t => text(weight: 700, fill: _ps-rainbow, t)))
  let card = block(width: width, spacing: 0pt, radius: 16pt, inset: 3.5pt,
    fill: gradient.linear(..std.color.map.rainbow, angle: 30deg), inner)
  _with-shadow(card, dx: 0pt, dy: 0pt, radius: 16pt, fill: none,
    under: s => place(dx: -6pt, dy: -6pt, rect(width: s.width + 12pt, height: s.height + 12pt, radius: 20pt, fill: _ps-pink.transparentize(80%))))
}

#let _ps-caution(content, icon: auto, width: auto, accent: _ps-pink, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, rgb("1d0640")), stroke: _or(stroke, 2pt + gradient.linear(..std.color.map.rainbow)), radius: 14pt, inset: (x: 10pt, y: 5pt),
  _ct(content, _ct-mark(icon, text(weight: 700, fill: _ps-rainbow)[✦✦]), ink: white))

#let Psychedelic = (
  caution_theme: _ps-caution,
  popup_theme: _ps-popup,
  slide_theme: Psychedelic-header_slide,
  title_theme: Psychedelic-title_slide,
  page_theme: Psychedelic-page-setter,
  default-color: _ps-pink,
  emph-color: white,
  progress_theme: _ps-progress,
  button_theme: (body, color, tcolor) => box(
    fill: gradient.linear(rgb("ff2bd6"), rgb("ffe600"), rgb("00f0ff")),
    stroke: none,
    radius: 20pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: black)[#body],
  ),
)

// ---- Island（南国：空と海，珊瑚，波） ----------------------------

#let _is-coral = rgb("ff6f59")
#let _is-sea = rgb("0aa5b8")
#let _is-navy = rgb("08415c")
#let _is-sun = rgb("ffb627")

// 波線（幅 width，振幅 amp，波長 wl）
#let _wave(width: 900pt, amp: 4pt, wl: 24pt, stroke: 3pt + _is-sea) = {
  let n = int(calc.ceil(width / wl))
  curve(
    stroke: stroke,
    curve.move((0pt, 0pt)),
    ..range(n).map(i => curve.quad(
      (i * wl + wl / 2, if calc.even(i) { -amp * 2 } else { amp * 2 }),
      ((i + 1) * wl, 0pt),
    )),
  )
}

#let Island-header_slide(title, now: 0, end: 0, color: _is-coral, tcolor: white, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _is-navy,
  current-headings: current-headings,
  mark: white,
  mark-inside: true,
  title-fmt: t => box(
    fill: _is-coral,
    inset: (x: 14pt, y: 6pt),
    outset: (left: 20pt),
    radius: (right: 20pt),
    text(size: 1.1em, fill: white, t),
  ),
  number-fmt: (now, end) => text(size: .7em, fill: _is-navy)[#fa-icon("umbrella-beach", solid: true, fill: _is-sea) #now/#end],
  rule: () => _wave(),
  rule2: none,
)

#let Island-title_slide(color: _is-coral, tcolor: white, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 4pt,
    text(1.1em, fill: _is-sun, fa-icon("sun", solid: true)),
    pad(y: 4pt, text(fill: _is-coral, t)),
    box(width: 70%, height: 10pt, clip: true, place(dy: 5pt, _wave(width: 600pt, wl: 30pt, stroke: 3pt + _is-sea))),
    box(width: 60%, height: 10pt, clip: true, place(dy: 5pt, _wave(width: 600pt, wl: 30pt, stroke: 2pt + _is-sea.lighten(40%)))),
  ),
  top: 0em,
)

#let Island-page-setter(footer: none, body) = {
  set page(
    fill: gradient.linear(rgb("e0f7ff"), rgb("c9f2ef"), rgb("fff3d6"), angle: 90deg),
    footer: text(10pt, fill: _is-navy, footer),
  )
  set text(fill: _is-navy)
  body
}

// 進捗：画面下端の波の上を帆船が渡っていく
#let _is-progress(r, accent) = layout(size => {
  let W = size.width
  let y = size.height - 9pt
  // 海（これから進む所は淡く，通った所は濃く）
  place(dy: y, box(width: W, height: 10pt, clip: true, place(dy: 4pt, _wave(width: W + 30pt, amp: 1.5pt, wl: 16pt, stroke: 1.5pt + _is-sea.transparentize(65%)))))
  place(dy: y, box(width: W * r, height: 10pt, clip: true, place(dy: 4pt, _wave(width: W + 30pt, amp: 1.5pt, wl: 16pt, stroke: 2pt + _is-sea))))
  // 船
  let x = calc.max(0pt, W * r - 12pt)
  place(dx: x, dy: y - 13pt, text(17pt, fill: _is-coral, fa-icon("sailboat", solid: true)))
})

// 板：白い板の下端に波，珊瑚色の見出し
#let _is-popup(body, title: none, icon: none, width: auto, accent: _is-coral, fill: auto, stroke: auto) = {
  let card = block(width: width, fill: if fill == auto { white } else { fill },
    stroke: if stroke == auto { none } else { stroke }, radius: 12pt, clip: true, spacing: 0pt,
    inset: (x: 15pt, top: 12pt, bottom: 22pt),
    _pp-text(body, title, icon, ink: _is-navy, head: _is-coral))
  // 下端の波（2 重）
  let waves = s => {
    let wave(y, col, amp, n) = place(dy: y, curve(fill: col,
      curve.move((0pt, 0pt)),
      ..range(n).map(k => curve.quad((s.width * (k + .5) / n, if calc.even(k) { -amp } else { amp }), (s.width * (k + 1) / n, 0pt))),
      curve.line((s.width, s.height - y)), curve.line((0pt, s.height - y)), curve.close()))
    box(width: s.width, height: s.height, clip: true, radius: 12pt, {
      wave(s.height - 13pt, _is-sea.transparentize(55%), 4pt, 6)
      wave(s.height - 8pt, _is-sea, 3pt, 8)
    })
  }
  _with-shadow(card, dx: 3pt, dy: 5pt, radius: 12pt, fill: _is-navy.transparentize(70%), over: waves)
}

#let _is-caution(content, icon: auto, width: auto, accent: _is-coral, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, white), stroke: _or(stroke, (left: 4pt + _is-coral)), radius: (right: 12pt, left: 2pt), inset: (left: 8pt, right: 12pt, y: 5pt),
  _ct(content, _ct-mark(icon, text(fill: _is-sun, fa-icon("sun", solid: true))), ink: _is-navy))

#let Island = (
  caution_theme: _is-caution,
  popup_theme: _is-popup,
  slide_theme: Island-header_slide,
  title_theme: Island-title_slide,
  page_theme: Island-page-setter,
  default-color: _is-coral,
  emph-color: white,
  progress_theme: _is-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _is-coral,
    stroke: none,
    radius: (right: 20pt, left: 6pt),
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: white)[#body],
  ),
)


// ---- 冬のテーマ共通 ------------------------------------------------

// ---- Snowfall（雪の夜） --------------------------------------------

#let _sn-ice = rgb("a8dadc")
#let _sn-night = rgb("0b1d3a")

// 背景に散らす雪
#let _snow(n: 90, seed: 11) = {
  let r = _rand(3 * n, seed: seed)
  for i in range(n) {
    let size = 1pt + r.at(3 * i + 2) * 2.5pt
    place(dx: r.at(3 * i) * 100%, dy: r.at(3 * i + 1) * 100%, circle(
      radius: size,
      fill: white.transparentize(30% + r.at(3 * i + 2) * 50%),
    ))
  }
}

#let Snowfall-header_slide(title, now: 0, end: 0, color: _sn-ice, tcolor: _sn-night, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _sn-ice,
  current-headings: current-headings,
  title-fmt: t => text(size: 1.15em, fill: white, t),
  number-fmt: (now, end) => text(size: .7em, fill: _sn-ice)[#now/#end],
  // 細い線の上に雪の結晶を並べる
  rule: () => {
    place(line(length: 100% + 2 * _bleed, stroke: 1.5pt + _sn-ice))
    for i in range(16) {
      place(dx: 30pt + i * 55pt, dy: -6.5pt, box(fill: _sn-night, inset: (x: 2pt), text(10pt, fill: white, fa-icon("snowflake", solid: true))))
    }
  },
)

#let Snowfall-title_slide(color: _sn-ice, tcolor: _sn-night, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 8pt,
    text(1.3em, fill: white, fa-icon("snowflake", solid: true)),
    pad(y: 4pt, text(fill: white, t)),
    line(length: 50%, stroke: 1.5pt + _sn-ice),
  ),
  top: 0em,
)

#let Snowfall-page-setter(footer: none, body) = {
  set page(
    fill: gradient.linear(_sn-night, rgb("1d3b6e"), angle: 90deg),
    background: _snow(),
    footer: text(10pt, fill: _sn-ice, footer),
  )
  set text(fill: rgb("eef6ff"))
  body
}

// 進捗：雪が積もっていき，先頭に雪だるま
#let _sn-progress(r, accent) = layout(size => {
  let W = size.width
  let H = size.height
  let len = W * r
  let rr = _rand(200, seed: 5)
  // 小さな山を重ねて積雪にする
  place(dy: H - 6pt, rect(width: len, height: 6pt, fill: white.transparentize(8%)))
  let n = int(len / 9pt)
  for i in range(n) {
    let rad = 5pt + rr.at(calc.rem(i, 200)) * 5pt
    place(dx: i * 9pt - rad / 2, dy: H - 6pt - rad * .6, ellipse(width: rad * 2.2, height: rad * 1.4, fill: white.transparentize(8%)))
  }
  place(dx: calc.max(0pt, len - 8pt), dy: H - 26pt, text(18pt, fill: white, fa-icon("snowman", solid: true)))
})
// 板：夜空色の板の上に雪が積もっている
#let _sn-popup(body, title: none, icon: none, width: auto, accent: _sn-ice, fill: auto, stroke: auto) = {
  let card = block(width: width, fill: if fill == auto { _sn-night.lighten(8%) } else { fill },
    stroke: if stroke == auto { 1pt + _sn-ice.transparentize(40%) } else { stroke }, radius: 6pt, spacing: 0pt,
    inset: (x: 15pt, top: 15pt, bottom: 12pt),
    _pp-text(body, title, if icon != none { icon } else { fa-icon("snowflake", solid: true) }, ink: white, head: _sn-ice))
  // 上端の積雪：なだらかに盛り上がった一つながりの形と，ところどころ垂れた雪
  let snow = s => {
    let n = calc.max(4, int(s.width / 40pt))
    let hs = (9pt, 6pt, 11pt, 7pt, 10pt, 5pt)
    let pts = range(n).map(k => {
      let x1 = s.width * (k + 1) / n
      let xm = s.width * (k + .5) / n
      curve.quad((xm, -hs.at(calc.rem(k, 6)) * 1.6), (x1 + (if k == n - 1 { 3pt } else { 0pt }), -2pt))
    })
    place(curve(fill: white, stroke: .5pt + _sn-ice.transparentize(50%),
      curve.move((-3pt, 3pt)), curve.line((-3pt, -2pt)), ..pts,
      curve.line((s.width + 3pt, 3pt)),
      // 下端：ところどころ垂れる
      ..range(n).rev().map(k => {
        let xm = s.width * (k + .5) / n
        let d = if calc.rem(k, 3) == 1 { 9pt } else { 4pt }
        curve.quad((xm, d * 1.4), (s.width * k / n, 3pt))
      }),
      curve.close()))
  }
  _with-shadow(card, dx: 3pt, dy: 4pt, fill: black.transparentize(50%), over: snow)
}

// 夜空色の小箱の上に雪がうっすら積もる
#let _sn-caution(content, icon: auto, width: auto, accent: _sn-ice, fill: auto, stroke: auto) = {
  let b = box(width: width, fill: _or(fill, _sn-night.lighten(8%)), stroke: _or(stroke, .8pt + _sn-ice.transparentize(30%)), radius: 5pt,
    inset: (x: 9pt, top: 7pt, bottom: 5pt),
    _ct(content, _ct-mark(icon, text(fill: white, fa-icon("snowflake", solid: true))), ink: white))
  _with-shadow(b, fill: none, over: s => {
    place(dx: -1.5pt, dy: -3pt, rect(width: s.width + 3pt, height: 5pt, radius: 2.5pt, fill: white))
    for (x, r) in ((.15, 4pt), (.45, 5pt), (.8, 3.5pt)) { place(dx: s.width * x - r, dy: -r - 1pt, ellipse(width: 2 * r, height: 1.4 * r, fill: white)) }
  })
}

#let Snowfall = (
  caution_theme: _sn-caution,
  popup_theme: _sn-popup,
  slide_theme: Snowfall-header_slide,
  title_theme: Snowfall-title_slide,
  page_theme: Snowfall-page-setter,
  default-color: _sn-ice,
  emph-color: _sn-night,
  box-fill: _sn-night.transparentize(30%),   // 雪が透けすぎないように
  progress_theme: _sn-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _sn-night.transparentize(30%),
    stroke: 1.5pt + _sn-ice,
    radius: 20pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: white)[#body],
  ),
)

// ---- Frost（氷） ----------------------------------------------------

#let _fr-ice = rgb("2b7bbf")
#let _fr-pale = rgb("9fd3f5")
#let _fr-ink = rgb("1d3557")

// 線からつららを垂らす
#let _icicles(n: 70, step: 13pt, seed: 3) = {
  let r = _rand(n, seed: seed)
  place(line(length: 100% + 2 * _bleed, stroke: 3pt + _fr-pale))
  for i in range(n) {
    let len = 5pt + r.at(i) * 15pt
    place(dx: i * step, dy: 1pt, polygon(
      fill: gradient.linear(_fr-pale.darken(5%), _fr-pale.transparentize(70%), angle: 90deg),
      (0pt, 0pt), (9pt, 0pt), (4.5pt, len),
    ))
  }
}

#let Frost-header_slide(title, now: 0, end: 0, color: _fr-ice, tcolor: white, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _fr-ice,
  current-headings: current-headings,
  title-fmt: t => text(size: 1.15em, fill: _fr-ink, t),
  number-fmt: (now, end) => box(
    stroke: 1.5pt + _fr-pale,
    fill: white.transparentize(30%),
    inset: (x: 8pt, y: 4pt),
    radius: 3pt,
    text(size: .6em, fill: _fr-ice)[#now / #end],
  ),
  rule: () => _icicles(),
)

#let Frost-title_slide(color: _fr-ice, tcolor: white, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => {
    let flake = text(.7em, fill: _fr-pale, fa-icon("snowflake", solid: true))
    stack(
      spacing: 6pt,
      line(length: 70%, stroke: 2pt + _fr-pale),
      pad(y: 10pt, text(fill: _fr-ink)[#flake #h(.4em) #t #h(.4em) #flake]),
      line(length: 70%, stroke: 2pt + _fr-pale),
    )
  },
  top: 0em,
)

#let Frost-page-setter(footer: none, body) = {
  set page(
    fill: gradient.linear(white, rgb("e3f2fd"), rgb("cde8f7"), angle: 60deg),
    footer: text(10pt, fill: _fr-ice, footer),
  )
  set text(fill: _fr-ink)
  body
}

// 進捗：氷の上をスケーターが滑り，滑った跡が残る
#let _fr-progress(r, accent) = layout(size => {
  let W = size.width - 40pt
  let y = size.height - 7pt
  place(dx: 20pt, dy: y, line(length: W, stroke: 2pt + _fr-pale.transparentize(40%)))
  // 滑った跡（ゆるい S 字）
  let len = W * r
  if len > 10pt {
    let n = int(len / 30pt) + 1
    let step = len / n
    place(dx: 20pt, dy: y - 2pt, curve(
      stroke: (paint: _fr-ice.transparentize(30%), thickness: .8pt),
      curve.move((0pt, 0pt)),
      ..range(n).map(i => curve.quad((i * step + step / 2, if calc.even(i) { -3pt } else { 3pt }), ((i + 1) * step, 0pt))),
    ))
  }
  place(dx: 20pt + len - 6pt, dy: y - 19pt, text(17pt, fill: _fr-ice, fa-icon("person-skating", solid: true)))
})
// 板：すりガラスの板，下端からつらら
#let _fr-popup(body, title: none, icon: none, width: auto, accent: _fr-ice, fill: auto, stroke: auto) = {
  let card = block(width: width, fill: if fill == auto { white.transparentize(15%) } else { fill },
    stroke: if stroke == auto { 1.2pt + _fr-pale } else { stroke }, radius: 8pt, spacing: 0pt,
    inset: (x: 15pt, y: 12pt),
    _pp-text(body, title, icon, ink: _fr-ink, head: _fr-ice, rule: .6pt + _fr-pale))
  let icicles = s => {
    let n = calc.max(5, int(s.width / 18pt))
    for k in range(1, n) {
      let x = s.width * k / n
      let L = (22pt, 12pt, 17pt, 8pt, 14pt).at(calc.rem(k, 5))
      place(polygon(fill: gradient.linear(_fr-pale.lighten(40%), _fr-pale.darken(5%), angle: 90deg), stroke: .6pt + _fr-ice.transparentize(40%),
        (x - 4.5pt, s.height - 1pt), (x + 4.5pt, s.height - 1pt), (x, s.height + L)))
    }
  }
  _with-shadow(card, dx: 2pt, dy: 4pt, radius: 8pt, fill: _fr-ink.transparentize(82%), over: icicles)
}

// すりガラスの小箱，下に小さなつらら
#let _fr-caution(content, icon: auto, width: auto, accent: _fr-ice, fill: auto, stroke: auto) = {
  let b = box(width: width, fill: _or(fill, white.transparentize(15%)), stroke: _or(stroke, 1pt + _fr-pale), radius: 5pt, inset: (x: 9pt, y: 5pt),
    _ct(content, _ct-mark(icon, text(fill: _fr-pale.darken(15%), fa-icon("snowflake", solid: true))), ink: _fr-ink))
  _with-shadow(b, fill: none, over: s => {
    let n = calc.max(3, int(s.width / 22pt))
    for k in range(1, n) {
      let x = s.width * k / n
      let L = (9pt, 5pt, 7pt).at(calc.rem(k, 3))
      place(polygon(fill: _fr-pale, (x - 3pt, s.height - .5pt), (x + 3pt, s.height - .5pt), (x, s.height + L)))
    }
  })
}

#let Frost = (
  caution_theme: _fr-caution,
  popup_theme: _fr-popup,
  slide_theme: Frost-header_slide,
  title_theme: Frost-title_slide,
  page_theme: Frost-page-setter,
  default-color: _fr-ice,
  emph-color: white,
  box-fill: white.transparentize(40%),   // すりガラス風
  progress_theme: _fr-progress,
  button_theme: (body, color, tcolor) => box(
    fill: white.transparentize(30%),
    stroke: 1.5pt + _fr-pale,
    radius: 6pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: _fr-ice)[#body],
  ),
)

// ---- Holiday（クリスマス） -----------------------------------------

#let _ho-green = rgb("0b3d2e")
#let _ho-red = rgb("c1121f")
#let _ho-gold = rgb("f4c95d")
#let _ho-cream = rgb("fdf6e3")

// 赤白のキャンディ柄
#let _candy = tiling(size: (14pt, 14pt), {
  place(rect(width: 100%, height: 100%, fill: white))
  for d in (-14pt, 0pt, 14pt) {
    place(line(start: (d, 14pt), end: (d + 14pt, 0pt), stroke: 4.5pt + _ho-red))
  }
})
#let _candy-bar(width: 100% + 2 * _bleed, height: 7pt) = rect(width: width, height: height, fill: _candy, stroke: none)

#let Holiday-header_slide(title, now: 0, end: 0, color: _ho-gold, tcolor: _ho-green, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _ho-gold,
  current-headings: current-headings,
  title-fmt: t => text(size: 1.15em, fill: _ho-cream)[#text(fill: rgb("52b788"), fa-icon("tree", solid: true)) #t],
  number-fmt: (now, end) => box(
    fill: _ho-red,
    inset: (x: 8pt, y: 4pt),
    radius: 10pt,
    text(size: .6em, fill: white)[#now / #end],
  ),
  rule: () => place(dy: -3pt, _candy-bar()),
)

#let Holiday-title_slide(color: _ho-gold, tcolor: _ho-green, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => {
    let icons = (
      text(fill: _ho-gold, fa-icon("bell", solid: true)),
      text(fill: white, fa-icon("snowflake", solid: true)),
      text(fill: _ho-red, fa-icon("gift", solid: true)),
      text(fill: white, fa-icon("snowflake", solid: true)),
      text(fill: _ho-gold, fa-icon("bell", solid: true)),
    )
    stack(
      spacing: 8pt,
      text(.6em, icons.join(h(.8em))),
      _candy-bar(width: 70%, height: 8pt),
      pad(y: 6pt, text(fill: _ho-gold, t)),
      _candy-bar(width: 70%, height: 8pt),
    )
  },
  top: 0em,
)

#let Holiday-page-setter(footer: none, body) = {
  set page(
    fill: gradient.radial(rgb("14553f"), _ho-green, rgb("06261c"), center: (50%, 40%), radius: 90%),
    footer: text(10pt, fill: _ho-gold, footer),
  )
  set text(fill: _ho-cream)
  body
}

// 進捗：電飾が端から順に点いていく
#let _ho-progress(r, accent) = layout(size => {
  let W = size.width
  let y = size.height - 16pt
  let gap = 26pt
  let n = int(W / gap)
  // たるんだ電線
  place(dy: y, curve(
    stroke: 1pt + rgb("2d6a4f").darken(20%),
    curve.move((0pt, 0pt)),
    ..range(n + 1).map(i => curve.quad((i * gap + gap / 2, 5pt), ((i + 1) * gap, 0pt))),
  ))
  let colors = (_ho-red, _ho-gold, rgb("52b788"), rgb("4cc9f0"))
  for i in range(n) {
    let x = i * gap + gap / 2
    let lit = x <= W * r
    let c = colors.at(calc.rem(i, colors.len()))
    if lit {
      place(dx: x - 7pt, dy: y - 2pt, circle(radius: 7pt, fill: gradient.radial(c.transparentize(40%), c.transparentize(100%))))
    }
    place(dx: x - 2.5pt, dy: y + 2pt, rect(width: 5pt, height: 3pt, fill: rgb("555555")))
    place(dx: x - 3pt, dy: y + 4.5pt, ellipse(width: 6pt, height: 8pt, fill: if lit { c } else { rgb("3a4a40") }))
  }
})
// 板：赤い枠のカードに金のリボン
#let _ho-popup(body, title: none, icon: none, width: auto, accent: _ho-gold, fill: auto, stroke: auto) = {
  let card = block(width: width, fill: if fill == auto { _ho-cream } else { fill },
    stroke: if stroke == auto { 2.5pt + _ho-red } else { stroke }, radius: 4pt, spacing: 0pt,
    inset: (x: 16pt, top: 18pt, bottom: 13pt),
    _pp-text(body, title, icon, ink: _ho-green, head: _ho-red, rule: (paint: _ho-gold, thickness: 1pt, dash: (5pt, 3pt))))
  // 上端中央のリボン
  let bow = s => place(dx: s.width / 2 - 22pt, dy: -14pt, scale(140%, origin: top + left, reflow: true, box(width: 32pt, height: 20pt, {
    place(polygon(fill: _ho-gold, stroke: .6pt + _ho-gold.darken(30%), (16pt, 10pt), (0pt, 0pt), (2pt, 20pt)))
    place(polygon(fill: _ho-gold, stroke: .6pt + _ho-gold.darken(30%), (16pt, 10pt), (32pt, 0pt), (30pt, 20pt)))
    place(dx: 11pt, dy: 5pt, circle(radius: 5pt, fill: _ho-gold.darken(10%), stroke: .6pt + _ho-gold.darken(35%)))
  })))
  _with-shadow(card, dx: 3pt, dy: 5pt, radius: 4pt, fill: black.transparentize(55%), over: bow)
}

// プレゼントの荷札：左に穴と赤い紐
#let _ho-caution(content, icon: auto, width: auto, accent: _ho-gold, fill: auto, stroke: auto) = {
  let b = box(width: width, fill: _or(fill, _ho-cream), stroke: _or(stroke, 1pt + _ho-gold.darken(20%)),
    radius: (left: 10pt, right: 2pt), inset: (left: 18pt, right: 10pt, y: 5pt),
    _ct(content, _ct-mark(icon, text(fill: _ho-red, fa-icon("gift", solid: true))), ink: _ho-green))
  _with-shadow(b, dx: 2pt, dy: 2pt, radius: (left: 10pt, right: 2pt), fill: black.transparentize(65%), over: s => {
    place(dx: 6pt, dy: s.height / 2 - 3pt, circle(radius: 3pt, fill: _ho-green, stroke: 1pt + _ho-gold))
    place(curve(stroke: (paint: _ho-red, thickness: 1.4pt, cap: "round"), curve.move((9pt, s.height / 2)), curve.quad((-6pt, s.height / 2 - 10pt), (-14pt, -6pt))))
  })
}

#let Holiday = (
  caution_theme: _ho-caution,
  popup_theme: _ho-popup,
  slide_theme: Holiday-header_slide,
  title_theme: Holiday-title_slide,
  page_theme: Holiday-page-setter,
  default-color: _ho-gold,
  emph-color: _ho-green,
  progress_theme: _ho-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _ho-red,
    stroke: 1.5pt + _ho-gold,
    radius: 6pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: white)[#body],
  ),
)

// ---- Hatch（卵：進むにつれてひびが入り，最後に生まれる） ------------

#let _ha-brown = rgb("6b4a2f")
#let _ha-ink = rgb("4a3426")
#let _ha-shell = rgb("fffaf0")
#let _ha-yolk = rgb("f6c445")
#let _ha-orange = rgb("c97a12")

// 卵の輪郭（幅 w，高さ h．上がやや細い）
#let _egg-curve(w, h, fill: _ha-shell, stroke: 2pt + _ha-brown) = {
  let st = if stroke == none { none } else { (paint: stroke.paint, thickness: stroke.thickness, join: "round", cap: "round") }
  // 継ぎ目が目立たないよう，右側の一番太いところから描き始める
  curve(
    fill: fill,
    stroke: st,
    curve.move((w, h * .58)),
    curve.cubic((w, h * .85), (w / 2 + w * .30, h), (w / 2, h)),
    curve.cubic((w / 2 - w * .30, h), (0pt, h * .85), (0pt, h * .58)),
    curve.cubic((0pt, h * .26), (w / 2 - w * .26, 0pt), (w / 2, 0pt)),
    curve.cubic((w / 2 + w * .26, 0pt), (w, h * .26), (w, h * .58)),
    curve.close(mode: "straight"),
  )
}

// ジグザグのひび（x0 から x1 まで，高さ y のあたり）
#let _crack(x0, x1, y, teeth: 6, amp: 2.5pt, stroke: (paint: _ha-brown, thickness: 1.1pt, cap: "round", join: "round")) = {
  let n = teeth
  let pts = range(n + 1).map(i => (x0 + (x1 - x0) * i / n, y + if calc.even(i) { -amp } else { amp }))
  curve(stroke: stroke, curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p)))
}

// ひよこの顔（中心 (cx, cy)，半径 r）
#let _chick(cx, cy, r) = {
  place(dx: cx - r, dy: cy - r, circle(radius: r, fill: _ha-yolk, stroke: 1.2pt + _ha-brown))
  place(dx: cx - r * .42 - 1.6pt, dy: cy - r * .25 - 1.6pt, circle(radius: 1.6pt, fill: _ha-ink))
  place(dx: cx + r * .42 - 1.6pt, dy: cy - r * .25 - 1.6pt, circle(radius: 1.6pt, fill: _ha-ink))
  place(polygon(fill: rgb("f08a24"), (cx - 3pt, cy + 1pt), (cx + 3pt, cy + 1pt), (cx, cy + 5pt)))
  // ほっぺ
  place(dx: cx - r * .75, dy: cy + r * .05, ellipse(width: 4pt, height: 2.5pt, fill: rgb("f4a6a6")))
  place(dx: cx + r * .75 - 4pt, dy: cy + r * .05, ellipse(width: 4pt, height: 2.5pt, fill: rgb("f4a6a6")))
}

// 番号入りの卵．進み具合 r（0〜1）でひびが増え，1 で生まれる
#let _egg-badge(now, end) = {
  let w = 38pt
  let h = 48pt
  let r = if type(now) == int and type(end) == int { (now - 1) / calc.max(1, end - 1) } else { 1.0 }
  // 番号：縦長の卵に合わせて，上に今・下に全体の分数の形
  let nums = {
    set text(size: 10.5pt, fill: _ha-ink, weight: 700)
    place(dy: h * .36, box(width: w, align(center, [#now])))
    place(dx: w * .32, dy: h * .62, line(length: w * .36, stroke: 1.1pt + _ha-brown))
    place(dy: h * .66, box(width: w, align(center, [#end])))
  }
  box(width: w, height: h, {
    if r < 1 {
      place(_egg-curve(w, h))
      nums
      // ひび：卵の輪郭の内側（高さ 27% の位置で幅 12%〜88%）に収める
      //   25% で右から半分，50% で横断，75% で上に 2 本枝分かれ
      let y = h * .27
      let (x0, x1) = (w * .12, w * .88)
      let teeth = 6
      let vx(i) = x0 + (x1 - x0) * i / teeth
      let vy(i) = y + if calc.even(i) { -2.5pt } else { 2.5pt }
      let st = (paint: _ha-brown, thickness: 1.1pt, cap: "round", join: "round")
      if r >= .25 and r < .5 { place(_crack(vx(3), x1, y, teeth: 3)) }
      if r >= .5 { place(_crack(x0, x1, y, teeth: teeth)) }
      if r >= .75 {
        place(line(start: (vx(2), vy(2)), end: (vx(2) - 2pt, vy(2) - 6pt), stroke: st))
        place(line(start: (vx(4), vy(4)), end: (vx(4) + 2pt, vy(4) - 6pt), stroke: st))
      }
    } else {
      // 生まれた！：ひよこ，下半分の殻，跳ね上がった上の殻
      _chick(w / 2, h * .30, 12pt)
      // 下半分の殻．番号も他の卵と同じ位置に描き，殻の縁より上（今の番号）は見切れさせる
      place(dy: h * .45, box(width: w, height: h * .55, clip: true, place(dy: -h * .45, {
        place(_egg-curve(w, h))
        nums
      })))
      let teeth = 6
      let pts = range(teeth + 1).map(i => (w * i / teeth, h * .45 + if calc.even(i) { 0pt } else { -5pt }))
      place(polygon(fill: _ha-shell, ..pts, (w, h * .45 + 2pt), (0pt, h * .45 + 2pt)))
      place(curve(stroke: 1.2pt + _ha-brown, curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p))))
      // 上の殻：ギザギザの縁を付けて，ひよこの頭に帽子のように載せる
      let cap-h = h * .30
      let cap = box(width: w, height: cap-h + 5pt, {
        place(box(width: w, height: cap-h, clip: true, _egg-curve(w, h)))
        let cp = range(teeth + 1).map(i => (w * i / teeth, cap-h + if calc.even(i) { 0pt } else { 5pt }))
        place(polygon(fill: _ha-shell, (0pt, cap-h - 2pt), ..cp, (w, cap-h - 2pt)))
        place(curve(stroke: 1.2pt + _ha-brown, curve.move(cp.first()), ..cp.slice(1).map(p => curve.line(p))))
      })
      place(dx: 6pt, dy: -17pt, rotate(-20deg, scale(78%, cap)))
    }
  })
}

// 巣の小枝のような線
#let _twig-rule() = {
  place(_chalk-line(width: 900pt, seed: 61, color: _ha-brown, thickness: 2.5pt, amp: 1.5pt, step: 22pt))
  place(dy: 2pt, _chalk-line(width: 900pt, seed: 62, color: rgb("a07850"), thickness: 1.5pt, amp: 2pt, step: 16pt))
  place(dy: -1.5pt, _chalk-line(width: 900pt, seed: 63, color: rgb("8a623e"), thickness: 1pt, amp: 2pt, step: 12pt))
}

#let Hatch-header_slide(title, now: 0, end: 0, color: _ha-orange, tcolor: white, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _ha-brown,
  current-headings: current-headings,
  title-fmt: t => text(size: 1.15em, fill: _ha-ink, t),
  number-fmt: (now, end) => box(width: 46pt),
  rule: () => _twig-rule(),
  badge: _egg-badge,
)

#let Hatch-title_slide(color: _ha-orange, tcolor: white, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 10pt,
    box(width: 3 * 26pt + 2 * 8pt, height: 33pt, {
      for i in range(3) { place(dx: i * 34pt, _egg-curve(26pt, 33pt, stroke: 1.5pt + _ha-brown)) }
    }),
    pad(y: 4pt, text(fill: _ha-ink, t)),
    box(width: 60%, height: 10pt, clip: true, place(dy: 5pt, _twig-rule())),
  ),
  top: 0em,
)

#let Hatch-page-setter(footer: none, body) = {
  set page(
    fill: gradient.linear(rgb("fffcf3"), rgb("fdf0d5"), angle: 90deg),
    footer: text(10pt, fill: _ha-brown, footer),
  )
  set text(fill: _ha-ink)
  body
}

// 板：卵の殻のような丸い板．上端にひび
#let _ha-popup(body, title: none, icon: none, width: auto, accent: _ha-orange, fill: auto, stroke: auto) = {
  let card = block(width: width, fill: if fill == auto { _ha-shell } else { fill },
    stroke: if stroke == auto { 1.2pt + _ha-brown.transparentize(50%) } else { stroke }, radius: 20pt, spacing: 0pt,
    inset: (x: 18pt, top: 16pt, bottom: 14pt),
    _pp-text(body, title, icon, ink: _ha-ink, head-fmt: t => box(fill: _ha-yolk, radius: 8pt, inset: (x: .5em, y: .2em), text(weight: 700, fill: _ha-ink, t))))
  // 右上のひび
  let crack = s => {
    let x0 = s.width - 95pt
    place(curve(stroke: (paint: _ha-brown, thickness: 1.6pt, join: "miter"),
      curve.move((x0, 0pt)), curve.line((x0 + 12pt, 14pt)), curve.line((x0 + 23pt, 6pt)), curve.line((x0 + 36pt, 20pt)),
      curve.line((x0 + 47pt, 9pt)), curve.line((x0 + 55pt, 17pt))))
  }
  _with-shadow(card, dx: 2pt, dy: 4pt, radius: 20pt, fill: _ha-brown.transparentize(75%), over: crack)
}

#let _ha-caution(content, icon: auto, width: auto, accent: _ha-orange, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, _ha-shell), stroke: _or(stroke, 1.2pt + _ha-brown.transparentize(30%)), radius: 12pt, inset: (x: 10pt, y: 5pt),
  _ct(content, _ct-mark(icon, box(baseline: 15%, _egg-curve(9pt, 12pt, fill: _ha-yolk, stroke: 1pt + _ha-brown))), ink: _ha-ink))

#let Hatch = (
  caution_theme: _ha-caution,
  popup_theme: _ha-popup,
  slide_theme: Hatch-header_slide,
  title_theme: Hatch-title_slide,
  page_theme: Hatch-page-setter,
  default-color: _ha-orange,
  emph-color: white,
  box-fill: white.transparentize(30%),
  progress_theme: (r, accent) => none,   // 進み具合は卵のひびで表す
  button_theme: (body, color, tcolor) => box(
    fill: _ha-shell,
    stroke: 1.5pt + _ha-brown,
    radius: 20pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: _ha-ink)[#body],
  ),
)

// ---- Scroll（古文書の巻物：古びた紙，筆の線，朱の落款） ----------------

#let _sc-paper = rgb("f1dfba")
#let _sc-edge = rgb("d2b480")
#let _sc-ink = rgb("3b2a1a")
#let _sc-sepia = rgb("7a5230")
#let _sc-vermilion = rgb("b8392b")
#let _sc-roll = 13pt   // 左右の巻いた紙の幅

// 筆で引いたような線（長さ len，最大の太さ t）．入りと抜きが細く，縁が少し揺れる
#let _brush(len, t: 4pt, seed: 3, color: _sc-ink) = {
  let n = 40
  let r = _rand(2 * (n + 1), seed: seed)
  let thick(i) = {
    let x = i / n
    // 入りは素早く太く，抜きはゆっくり細く
    let base = if x < .08 { x / .08 } else { calc.pow(1 - (x - .08) / .92, .45) }
    t * (.25 + .75 * base)
  }
  let top = range(n + 1).map(i => (len * i / n, -thick(i) / 2 + (r.at(i) - .5) * .8pt))
  let bot = range(n + 1).rev().map(i => (len * i / n, thick(i) / 2 + (r.at(n + 1 + i) - .5) * .8pt))
  polygon(fill: color.transparentize(8%), stroke: none, ..top, ..bot)
}

// 朱の落款（判子）
#let _seal(body, size: .6em, rot: -4deg) = box(rotate(rot, reflow: true, box(
  fill: gradient.linear(_sc-vermilion, _sc-vermilion.darken(12%), angle: 45deg),
  stroke: 1pt + _sc-vermilion.darken(30%),
  radius: 2.5pt,
  inset: (x: 6pt, y: 4pt),
  text(size: size, weight: 700, fill: rgb("fbefe0"), body),
)))

#let Scroll-header_slide(title, now: 0, end: 0, color: _sc-sepia, tcolor: _sc-paper, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _sc-sepia,
  current-headings: current-headings,
  title-fmt: t => text(size: 1.15em, fill: _sc-ink, t),
  number-fmt: (now, end) => _seal[#now / #end],
  // 巻いた紙の内側だけに筆の線を引く
  rule: () => layout(s => place(dx: _sc-roll + 10pt, dy: -2pt, _brush(s.width - 2 * _sc-roll - 20pt, t: 4.5pt, seed: 7))),
)

#let Scroll-title_slide(color: _sc-sepia, tcolor: _sc-paper, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 12pt,
    box(width: 60%, height: 8pt, place(dy: 4pt, _brush(14cm, t: 5pt, seed: 21))),
    pad(y: 4pt, text(fill: _sc-ink, t) + h(.4em) + box(baseline: 30%, _seal(text(1.6em)[學], size: .55em, rot: 6deg))),
    box(width: 50%, height: 8pt, place(dy: 4pt, _brush(11cm, t: 4pt, seed: 22))),
  ),
  top: 0em,
)

// 背景：古びた紙（しみと縁の焼け）と，左右の巻いた紙・軸
#let _sc-background = block(width: 100%, height: 100%, align(top + left, layout(size => {
  let (W, H) = (size.width, size.height)
  // しみ
  let r = _rand(3 * 12, seed: 17)
  for i in range(12) {
    let rad = 20pt + r.at(3 * i + 2) * 60pt
    place(dx: r.at(3 * i) * W - rad, dy: r.at(3 * i + 1) * H - rad, ellipse(
      width: 2 * rad,
      height: 1.5 * rad,
      fill: gradient.radial(_sc-sepia.transparentize(90%), _sc-sepia.transparentize(100%)),
    ))
  }
  // 上下の縁の焼け
  place(rect(width: W, height: 14pt, fill: gradient.linear(_sc-sepia.transparentize(70%), _sc-sepia.transparentize(100%), angle: 90deg)))
  place(dy: H - 14pt, rect(width: W, height: 14pt, fill: gradient.linear(_sc-sepia.transparentize(100%), _sc-sepia.transparentize(70%), angle: 90deg)))
  // 巻いた紙（筒）
  let roll = gradient.linear(_sc-edge.darken(35%), _sc-edge, _sc-paper.lighten(20%), _sc-edge, _sc-edge.darken(30%))
  for x in (0pt, W - _sc-roll) {
    place(dx: x, rect(width: _sc-roll, height: H, fill: roll))
  }
  // 巻きの影
  place(dx: _sc-roll, rect(width: 6pt, height: H, fill: gradient.linear(black.transparentize(75%), black.transparentize(100%))))
  place(dx: W - _sc-roll - 6pt, rect(width: 6pt, height: H, fill: gradient.linear(black.transparentize(100%), black.transparentize(75%))))
  // 軸の木口（上下）
  let knob = rect(width: _sc-roll + 4pt, height: 7pt, radius: 2pt, fill: gradient.linear(rgb("4a2c17"), rgb("7a4a28"), rgb("3a2010")))
  for x in (-2pt, W - _sc-roll - 2pt) {
    place(dx: x, dy: -2pt, knob)
    place(dx: x, dy: H - 5pt, knob)
  }
})))

// 進捗：羽根ペンが下端に墨の線を書き進める
#let _sc-progress(r, accent) = layout(size => {
  let x0 = _sc-roll + 14pt
  let L = size.width - 2 * x0
  let y = size.height - 14pt
  place(dx: x0, dy: y, line(length: L, stroke: (paint: _sc-sepia.transparentize(70%), thickness: .6pt, dash: "dotted")))
  if r > 0 { place(dx: x0, dy: y, _brush(L * r, t: 2.5pt, seed: 41)) }
  place(dx: x0 + L * r - 2pt, dy: y - 17pt, text(16pt, fill: _sc-sepia, fa-icon("feather-pointed", solid: true)))
})

#let Scroll-page-setter(footer: none, body) = {
  set page(
    fill: gradient.radial(_sc-paper.lighten(25%), _sc-paper, _sc-edge, center: (50%, 45%), radius: 85%),
    background: _sc-background,
    margin: (left: _sc-roll + 16pt, right: _sc-roll + 12pt),
    footer: text(10pt, fill: _sc-sepia, footer),
  )
  set text(fill: _sc-ink)
  body
}

// 板：左右に軸の付いた小さな巻物
#let _sc-popup(body, title: none, icon: none, width: auto, accent: _sc-vermilion, fill: auto, stroke: auto) = {
  let card = block(width: width, spacing: 0pt, inset: (x: 26pt, y: 13pt),
    fill: if fill == auto { gradient.linear(_sc-edge, _sc-paper, _sc-paper, _sc-paper, _sc-edge, angle: 0deg) } else { fill },
    stroke: if stroke == auto { (y: .8pt + _sc-sepia.transparentize(40%)) } else { stroke },
    _pp-text(body, title, icon, ink: _sc-ink, head: _sc-sepia, rule: .6pt + _sc-sepia.transparentize(50%)))
  // 左右の軸
  let rods = s => {
    for x in (-5pt, s.width - 7pt) {
      place(dx: x, dy: -6pt, rect(width: 12pt, height: s.height + 12pt, radius: 3pt,
        fill: gradient.linear(_sc-sepia.darken(30%), _sc-sepia.lighten(25%), _sc-sepia.darken(35%), angle: 0deg)))
      for y in (-9pt, s.height + 6pt) { place(dx: x + 2pt, dy: y, rect(width: 8pt, height: 4pt, radius: 1.5pt, fill: _sc-ink)) }
    }
  }
  _with-shadow(card, dx: 3pt, dy: 5pt, radius: 2pt, fill: _sc-ink.transparentize(70%), over: rods)
}

// 古い紙の切れ端に朱の落款（icon を渡すと落款の中身になる．既定は「注」）
#let _sc-caution(content, icon: auto, width: auto, accent: _sc-vermilion, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, gradient.linear(_sc-edge, _sc-paper.lighten(15%), _sc-paper.lighten(15%), _sc-edge, angle: 0deg)),
  stroke: _or(stroke, (y: .6pt + _sc-sepia.transparentize(40%))), inset: (x: 10pt, y: 5pt),
  _ct(content, if icon == none { none } else { box(baseline: 25%, _seal(_or(icon, "注"), size: .75em, rot: -5deg)) }, ink: _sc-ink, gap: .45em))

#let Scroll = (
  caution_theme: _sc-caution,
  popup_theme: _sc-popup,
  slide_theme: Scroll-header_slide,
  title_theme: Scroll-title_slide,
  page_theme: Scroll-page-setter,
  default-color: _sc-sepia,
  emph-color: _sc-paper,
  accent-color: _sc-vermilion,
  box-fill: _sc-paper.lighten(30%).transparentize(30%),
  progress_theme: _sc-progress,
  button_theme: (body, color, tcolor) => _seal(body, size: .8em, rot: 0deg),
)

// ---- Clay（粘土板：楔形文字風の刻み） ------------------------------

#let _cl-base = rgb("c9a27a")
#let _cl-light = rgb("e2c39c")
#let _cl-dark = rgb("8f6845")
#let _cl-ink = rgb("4a3020")     // 刻んだ溝の暗い部分
#let _cl-hi = rgb("f0dcc0")      // 刻みの縁の明るい部分
#let _cl-inset = 6pt             // 粘土板の外側の余白（石の台が見える）

// 刻んだように見せる：明るい縁を少しずらして下に置き，その上に暗い溝を重ねる
#let _incise(body, d: .7pt) = box({
  place(dx: d, dy: d, text(fill: _cl-hi, body))
  text(fill: _cl-ink, body)
})

// 楔（くさび）：三角の頭と細い尾．angle で向きを変える
#let _wedge(size: 1, angle: 0deg, fill: _cl-ink) = box(width: 8pt * size, height: 12pt * size, rotate(angle, origin: center, {
  let s = size
  place(dx: .6pt, dy: .6pt, polygon(fill: _cl-hi, (0pt, 0pt), (7pt * s, 0pt), (4pt * s, 3.5pt * s), (3.9pt * s, 11pt * s), (3.1pt * s, 11pt * s), (3pt * s, 3.5pt * s)))
  polygon(fill: fill, (0pt, 0pt), (7pt * s, 0pt), (4pt * s, 3.5pt * s), (3.9pt * s, 11pt * s), (3.1pt * s, 11pt * s), (3pt * s, 3.5pt * s))
}))

// 楔を並べた飾りの列（楔形文字風の模様．実在の文字ではない）
#let _wedge-row(n, seed: 5, size: 1.25) = {
  let r = _rand(n, seed: seed)
  let angles = (0deg, 0deg, -90deg, -45deg, 0deg, -90deg)
  stack(dir: ltr, spacing: 4pt, ..range(n).map(i => _wedge(size: size, angle: angles.at(int(r.at(i) * angles.len())))))
}

// 刻んだ線（暗い溝＋下に明るい縁）
#let _groove(len, t: 2pt) = {
  place(dy: t * .6, line(length: len, stroke: (paint: _cl-hi, thickness: t * .7, cap: "round")))
  place(line(length: len, stroke: (paint: _cl-ink.transparentize(15%), thickness: t, cap: "round")))
}

#let Clay-header_slide(title, now: 0, end: 0, color: _cl-dark, tcolor: _cl-hi, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _cl-ink,
  current-headings: current-headings,
  top: 12pt,
  title-fmt: t => _incise(text(size: 1.15em, t), d: .9pt),
  // 番号：押し込んだ楕円のくぼみの中
  number-fmt: (now, end) => box(
    fill: gradient.linear(_cl-dark.transparentize(40%), _cl-light.transparentize(40%), angle: 90deg),
    radius: 50%,
    inset: (x: 10pt, y: 4pt),
    _incise(text(size: .65em)[#now / #end], d: .6pt),
  ),
  rule: () => layout(s => place(dx: _cl-inset + 14pt, _groove(s.width + 2 * _bleed - 2 * _cl-inset - 28pt, t: 2.2pt))),
)

#let Clay-title_slide(color: _cl-dark, tcolor: _cl-hi, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 8pt,
    _wedge-row(12, seed: 3),
    box(width: 60%, height: 4pt, layout(s => _groove(s.width, t: 1.8pt))),
    pad(y: 2pt, _incise(t, d: 1.2pt)),
    box(width: 60%, height: 4pt, layout(s => _groove(s.width, t: 1.8pt))),
    _wedge-row(8, seed: 8),
  ),
  top: 0em,
)

// 背景：石の台の上の粘土板（粒，ひび，縁の陰影）
#let _cl-background = block(width: 100%, height: 100%, align(top + left, layout(size => {
  let (W, H) = (size.width, size.height)
  let i0 = _cl-inset
  let (w, h) = (W - 2 * i0, H - 2 * i0)
  // 影
  place(dx: i0 + 3pt, dy: i0 + 4pt, rect(width: w, height: h, radius: 18pt, fill: black.transparentize(45%)))
  // 板
  place(dx: i0, dy: i0, rect(width: w, height: h, radius: 18pt, fill: gradient.radial(_cl-light, _cl-base, _cl-base.darken(8%), center: (40%, 35%), radius: 95%)))
  // 縁の陰影（左上が明るく，右下が暗い）
  place(dx: i0, dy: i0, rect(width: w, height: h, radius: 18pt, fill: none, stroke: 3pt + gradient.linear(_cl-hi, _cl-base, _cl-dark, angle: 35deg)))
  // 粒
  let r = _rand(3 * 160, seed: 29)
  for k in range(160) {
    let c = if calc.even(k) { _cl-dark.transparentize(60%) } else { _cl-hi.transparentize(40%) }
    place(dx: i0 + 10pt + r.at(3 * k) * (w - 20pt), dy: i0 + 10pt + r.at(3 * k + 1) * (h - 20pt), circle(radius: .4pt + r.at(3 * k + 2) * .9pt, fill: c))
  }
  // 隅の小さなひび
  let crack(pts) = {
    place(curve(stroke: (paint: _cl-hi, thickness: .8pt, join: "round"), curve.move((pts.first().at(0) + .6pt, pts.first().at(1) + .6pt)), ..pts.slice(1).map(p => curve.line((p.at(0) + .6pt, p.at(1) + .6pt)))))
    place(curve(stroke: (paint: _cl-ink.transparentize(30%), thickness: .9pt, join: "round"), curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p))))
  }
  crack(((W - i0 - 2pt, i0 + 150pt), (W - i0 - 14pt, i0 + 156pt), (W - i0 - 20pt, i0 + 170pt), (W - i0 - 34pt, i0 + 174pt)))
  crack(((i0 + 2pt, H - i0 - 70pt), (i0 + 12pt, H - i0 - 64pt), (i0 + 18pt, H - i0 - 50pt), (i0 + 30pt, H - i0 - 46pt)))
})))

// 進捗：下端に楔が一つずつ押されていく
#let _cl-progress(r, accent) = layout(size => {
  let x0 = _cl-inset + 18pt
  let L = size.width - 2 * x0
  let y = size.height - _cl-inset - 20pt
  let step = 13pt
  let n = int(L / step)
  let rr = _rand(n, seed: 13)
  let angles = (0deg, 0deg, -90deg, -45deg)
  // まだ押していない所：薄い下書きの線
  place(dx: x0, dy: y + 6pt, line(length: L, stroke: (paint: _cl-dark.transparentize(60%), thickness: .5pt, dash: "dotted")))
  for i in range(n) {
    if (i + 1) / n <= r + 1e-9 {
      place(dx: x0 + i * step, dy: y - 2pt, _wedge(size: .85, angle: angles.at(int(rr.at(i) * angles.len()))))
    }
  }
})

#let Clay-page-setter(footer: none, body) = {
  set page(
    fill: gradient.radial(rgb("3a332e"), rgb("1f1a17"), radius: 90%),
    background: _cl-background,
    margin: (left: _cl-inset + 20pt, right: _cl-inset + 16pt, top: _cl-inset, bottom: 40pt),
    footer: text(10pt, fill: _cl-ink, footer),
  )
  set text(fill: _cl-ink)
  body
}

// 板：浮き彫りの粘土板（左上が明るく，右下が暗い縁）
#let _cl-popup(body, title: none, icon: none, width: auto, accent: _cl-dark, fill: auto, stroke: auto) = {
  let card = block(width: width, spacing: 0pt, radius: 10pt, inset: (x: 16pt, y: 13pt),
    fill: if fill == auto { gradient.linear(_cl-light, _cl-base, angle: 60deg) } else { fill },
    stroke: if stroke == auto { none } else { stroke },
    _pp-text(body, title, icon, ink: _cl-ink, head: _cl-ink, rule: (paint: _cl-dark, thickness: 1.2pt, dash: (2pt, 3pt))))
  let bevel = s => {
    place(rect(width: s.width, height: s.height, radius: 10pt, stroke: (
      top: 2.5pt + _cl-hi, left: 2.5pt + _cl-hi, bottom: 2.5pt + _cl-dark, right: 2.5pt + _cl-dark)))
    // 四隅の小さな刻み
    for (x, y) in ((9pt, 9pt), (s.width - 13pt, 9pt), (9pt, s.height - 13pt), (s.width - 13pt, s.height - 13pt)) {
      place(dx: x, dy: y, polygon(fill: _cl-ink.transparentize(30%), (0pt, 0pt), (4pt, 2pt), (0pt, 4pt)))
    }
  }
  _with-shadow(card, dx: 3pt, dy: 5pt, radius: 10pt, fill: _cl-ink.transparentize(60%), over: bevel)
}

// 押し込んだくぼみの中に刻んだ文字と楔
#let _cl-caution(content, icon: auto, width: auto, accent: _cl-dark, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, gradient.linear(_cl-base, _cl-light, angle: 90deg)),
  stroke: _or(stroke, (top: 1.5pt + _cl-dark, left: 1.5pt + _cl-dark, bottom: 1.5pt + _cl-hi, right: 1.5pt + _cl-hi)), radius: 8pt, inset: (x: 10pt, y: 5pt),
  _ct(_incise(content, d: .5pt), _ct-mark(icon, box(baseline: 30%, _wedge(size: .8))), ink: _cl-ink))

#let Clay = (
  caution_theme: _cl-caution,
  popup_theme: _cl-popup,
  slide_theme: Clay-header_slide,
  title_theme: Clay-title_slide,
  page_theme: Clay-page-setter,
  default-color: _cl-dark.darken(15%),
  emph-color: _cl-hi,
  box-fill: _cl-light.transparentize(40%),
  progress_theme: _cl-progress,
  button_theme: (body, color, tcolor) => box(
    fill: gradient.linear(_cl-light, _cl-dark, angle: 90deg),
    stroke: .8pt + _cl-dark.darken(20%),
    radius: 10pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: _cl-ink, body),
  ),
)

// ---- Hiiro（緋色と金：校旗のような格式のある配色） -------------------
//   Hiiro            : ロゴなし
//   hiiro(logo: image("logo.png"))  : ヘッダーとタイトルにロゴを載せる
//   ※ ロゴは利用者が用意する（大学などのロゴは各組織の使用規程に従うこと）

#let _hi-red = rgb("b0172b")
#let _hi-deep = rgb("7d0f1e")
#let _hi-gold = rgb("c9a24a")
#let _hi-gold-l = rgb("ead39a")
#let _hi-ink = rgb("2a1f1f")
#let _hi-paper = rgb("fffdf8")

// 房飾り（長さ len，間隔 gap の金の糸）
#let _fringe(len, h: 6pt, gap: 4pt, color: _hi-gold) = box(width: len, height: h + 2pt, {
  place(line(length: len, stroke: 2pt + color))
  for i in range(int(len / gap)) {
    place(dx: i * gap + gap / 2, dy: 1pt, line(start: (0pt, 0pt), end: (0pt, h), stroke: (paint: color, thickness: 1.1pt, cap: "round")))
  }
})

// ロゴを白い台紙に載せる
#let _hi-logo(logo, height: .9em) = box(fill: white, radius: 3pt, inset: 2pt, baseline: 20%, box(height: height, logo))

// 板：緋色の見出しの帯に金の縁取り，下端に房（Hiiro）
#let _hi-popup(body, title: none, icon: none, width: auto, accent: _hi-red, fill: auto, stroke: auto) = {
  let card = block(width: width, spacing: 0pt,
    fill: if fill == auto { _hi-paper } else { fill },
    stroke: if stroke == auto { 1.5pt + _hi-gold } else { stroke }, {
      block(width: 100%, spacing: 0pt, fill: gradient.linear(_hi-red, _hi-deep, angle: 90deg), inset: (x: 14pt, y: if title != none or icon != none { .45em } else { 4pt }),
        if title != none or icon != none { align(left, text(weight: 700, fill: white)[#if icon != none [#icon #h(.3em)]#title]) })
      block(width: 100%, height: 1.5pt, spacing: 0pt, fill: _hi-gold)
      block(width: 100%, spacing: 0pt, inset: (x: 16pt, top: 11pt, bottom: 13pt), _pp-text(body, none, none, ink: _hi-ink, head: _hi-red))
    })
  let fringe = s => place(dx: 4pt, dy: s.height, _fringe(s.width - 8pt))
  _with-shadow(card, dx: 3pt, dy: 4pt, radius: 0pt, fill: _hi-deep.transparentize(75%), over: fringe)
}

// 緋色の小さな札に金の縁取り，下に房（Hiiro）
#let _hi-caution(content, icon: auto, width: auto, accent: _hi-red, fill: auto, stroke: auto) = {
  let b = box(width: width, fill: _or(fill, gradient.linear(_hi-red, _hi-deep, angle: 90deg)), stroke: _or(stroke, 1.2pt + _hi-gold), inset: (x: 10pt, y: 5pt),
    _ct(content, _ct-mark(icon, text(fill: _hi-gold-l)[◆]), ink: white))
  _with-shadow(b, fill: none, over: s => place(dx: 3pt, dy: s.height, _fringe(s.width - 6pt, h: 4pt, gap: 3pt)))
}

#let hiiro(logo: none) = {
  let header(title, now: 0, end: 0, color: _hi-red, tcolor: white, current-headings: 0, outline: false) = {
    set text(size: 23pt, weight: 700)
    set par(first-line-indent: 0em)
    // 赤い帯（左右と上は画面の端まで塗る）
    block(
      width: 100%,
      spacing: 0pt,
      fill: gradient.linear(_hi-red, _hi-deep, angle: 90deg),
      outset: (left: _bleed, right: 15pt, top: 2pt),
      inset: (top: 6pt, bottom: 8pt),
      {
        if outline { block(height: 14pt, spacing: 4pt, heading-outline(color: _hi-gold-l, current-headings: current-headings)) } else { v(6pt) }
        block(spacing: 0pt, {
          if logo != none { _hi-logo(logo); h(.5em) }
          if title in (none, []) { hide[あ] } else { _level-mark(_hi-gold-l); text(size: 1.1em, fill: white, title) }
          h(1fr)
          text(size: .65em, fill: _hi-gold-l)[#now / #end]
        })
      },
    )
    // 帯の下の房飾り
    place(dx: -_bleed, _fringe(2000pt))
    v(1.6em)
  }

  let title-slide(color: _hi-red, tcolor: white, ..args) = _title-slide(
    .._title-args(args),
    title-fmt: t => {
      // 垂れ幕：金の縁取りの赤い幕に，下端の房
      let banner = block(
        width: 78%,
        fill: gradient.linear(_hi-red, _hi-deep, angle: 90deg),
        stroke: (x: 2pt + _hi-gold, top: 2pt + _hi-gold),
        inset: (x: 18pt, y: 16pt),
        spacing: 0pt,
        if logo != none { stack(spacing: 10pt, _hi-logo(logo, height: .55em), text(fill: white, t)) } else { text(fill: white, t) },
      )
      stack(banner, box(width: 78%, layout(sz => _fringe(sz.width, h: 9pt, gap: 5pt))))
    },
    top: 0em,
  )

  // 進捗：画面下端の金の線に，房が一本ずつ増えていく
  let progress(r, accent) = layout(size => {
    let x0 = 20pt
    let L = size.width - 40pt
    let y = size.height - 14pt
    place(dx: x0, dy: y, line(length: L, stroke: 1pt + _hi-gold.transparentize(50%)))
    let gap = 6pt
    let n = int(L / gap)
    for i in range(n) {
      if (i + 1) / n <= r + 1e-9 {
        place(dx: x0 + i * gap + gap / 2, dy: y, line(end: (0pt, 7pt), stroke: (paint: _hi-gold, thickness: 1.2pt, cap: "round")))
      }
    }
    place(dx: x0, dy: y - .5pt, line(length: L * r, stroke: 2pt + _hi-gold))
  })

  (
    slide_theme: header,
    popup_theme: _hi-popup,
    caution_theme: _hi-caution,
    title_theme: title-slide,
    page_theme: (footer: none, body) => {
      set page(fill: _hi-paper, footer: text(10pt, fill: _hi-deep, footer))
      set text(fill: _hi-ink)
      body
    },
    default-color: _hi-red,
    emph-color: white,
    progress_theme: progress,
    button_theme: (body, color, tcolor) => box(
      fill: _hi-red,
      stroke: 1.2pt + _hi-gold,
      radius: 4pt,
      inset: (x: .6em, y: .3em),
      baseline: .3em,
      text(size: .8em, weight: 700, fill: white, body),
    ),
  )
}

#let Hiiro = hiiro()

// ---- Meiji（明治・大正のレトロモダン：生成りの紙，二重罫，朱，漢数字） ----

#let _mj-paper = rgb("f4ecd8")
#let _mj-ink = rgb("1f1a17")
#let _mj-sub = rgb("6b5a45")
#let _mj-red = rgb("b33a2a")
#let _mj-frame = 7pt    // 二重罫の枠の外側の位置（画面の端から）

// 漢数字（1〜99．それ以外はそのまま）
#let _kanji(n) = {
  if type(n) != int { return n }
  let d = ("〇", "一", "二", "三", "四", "五", "六", "七", "八", "九")
  if n < 10 { d.at(n) } else if n < 100 {
    let (t, o) = (int(n / 10), calc.rem(n, 10))
    (if t > 1 { d.at(t) } else { "" }) + "十" + (if o > 0 { d.at(o) } else { "" })
  } else { str(n) }
}

// 二重罫（太い線の下に細い線）
#let _double-rule(len, color: _mj-ink) = {
  place(line(length: len, stroke: 1.6pt + color))
  place(dy: 3.5pt, line(length: len, stroke: .6pt + color))
}

#let Meiji-header_slide(title, now: 0, end: 0, color: _mj-ink, tcolor: _mj-paper, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _mj-sub,
  current-headings: current-headings,
  top: 16pt,
  // 題名の左に朱の縦線
  // 節の始まりの印：朱の菱形
  mark: _ => {
    box(baseline: -.1em, rotate(45deg, origin: center + horizon, rect(width: .34em, height: .34em, fill: _mj-red)))
    h(.4em)
  },
  title-fmt: t => box(stack(dir: ltr, spacing: 8pt, box(width: 4pt, height: .95em, fill: _mj-red, baseline: 10%), text(size: 1.1em, fill: _mj-ink, t))),
  number-fmt: (now, end) => text(size: .6em, fill: _mj-sub)[第#_kanji(now)頁 #text(size: .8em)[／全#_kanji(end)頁]],
  rule: () => layout(s => place(dx: _mj-frame + 10pt, _double-rule(s.width + _bleed + 15pt - 2 * _mj-frame - 20pt))),
)

// 証書のような飾り枠の四隅の渦
#let _mj-curl(size: 14pt, color: _mj-red) = curve(
  stroke: (paint: color, thickness: 1.2pt, cap: "round"),
  curve.move((0pt, size)),
  curve.cubic((0pt, size * .3), (size * .3, 0pt), (size, 0pt)),
  curve.move((size * .35, size * .35)),
  curve.cubic((size * .55, size * .2), (size * .75, size * .3), (size * .6, size * .5)),
)

#let Meiji-title_slide(color: _mj-ink, tcolor: _mj-paper, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => box(width: 78%, {
    let body = pad(x: 26pt, y: 20pt, stack(spacing: 12pt, text(fill: _mj-ink, t), line(length: 30%, stroke: 2pt + _mj-red)))
    // 二重の枠
    block(stroke: 2pt + _mj-ink, inset: 4pt, spacing: 0pt, block(width: 100%, stroke: .7pt + _mj-ink, spacing: 0pt, body))
    // 四隅の渦（枠の内側）
    let c = 14pt
    place(top + left, dx: 9pt, dy: 9pt, _mj-curl(size: c))
    place(top + right, dx: -9pt, dy: 9pt, scale(x: -100%, _mj-curl(size: c)))
    place(bottom + left, dx: 9pt, dy: -9pt, scale(y: -100%, _mj-curl(size: c)))
    place(bottom + right, dx: -9pt, dy: -9pt, scale(x: -100%, y: -100%, _mj-curl(size: c)))
  }),
  top: 0em,
)

// 背景：古い紙と，画面を囲む二重罫の枠
#let _mj-background = block(width: 100%, height: 100%, align(top + left, layout(size => {
  let (W, H) = (size.width, size.height)
  // しみ
  let r = _rand(3 * 8, seed: 71)
  for i in range(8) {
    let rad = 30pt + r.at(3 * i + 2) * 70pt
    place(dx: r.at(3 * i) * W - rad, dy: r.at(3 * i + 1) * H - rad, ellipse(width: 2 * rad, height: 1.4 * rad, fill: gradient.radial(_mj-sub.transparentize(92%), _mj-sub.transparentize(100%))))
  }
  let f = _mj-frame
  place(dx: f, dy: f, rect(width: W - 2 * f, height: H - 2 * f, stroke: 2pt + _mj-ink.transparentize(10%)))
  place(dx: f + 4pt, dy: f + 4pt, rect(width: W - 2 * f - 8pt, height: H - 2 * f - 8pt, stroke: .6pt + _mj-ink.transparentize(10%)))
  // 四隅の小さな菱形
  for (x, y) in ((f, f), (W - f, f), (f, H - f), (W - f, H - f)) {
    place(dx: x - 4pt, dy: y - 4pt, rotate(45deg, rect(width: 8pt, height: 8pt, fill: _mj-red)))
  }
})))

// 横から見た蒸気機関車（右向き．幅 30pt，高さ 18pt）
#let _locomotive(color: _mj-ink) = box(width: 30pt, height: 18pt, {
  // 運転室と窓
  place(dx: 0pt, dy: 2pt, rect(width: 9pt, height: 11pt, fill: color, radius: (top: 1pt)))
  place(dx: 2.5pt, dy: 4pt, rect(width: 4pt, height: 3.5pt, fill: _mj-paper))
  place(dx: -1pt, dy: 1pt, rect(width: 11pt, height: 1.6pt, fill: color))
  // ボイラー
  place(dx: 8pt, dy: 5.5pt, rect(width: 17pt, height: 7.5pt, fill: color, radius: (right: 3pt)))
  // 煙突と蒸気だめ
  place(dx: 20pt, dy: 0pt, polygon(fill: color, (0pt, 0pt), (4.5pt, 0pt), (3.6pt, 5.5pt), (.9pt, 5.5pt)))
  place(dx: 13pt, dy: 3pt, rect(width: 3.5pt, height: 3pt, fill: color, radius: (top: 1.5pt)))
  // 排障器
  place(polygon(fill: color, (25pt, 11pt), (30pt, 15pt), (25pt, 15pt)))
  // 台枠と動輪
  place(dx: 1pt, dy: 12.5pt, rect(width: 25pt, height: 1.5pt, fill: color))
  for (cx, rad) in ((5pt, 3.2pt), (13pt, 3.2pt), (21pt, 2.4pt)) {
    place(dx: cx - rad, dy: 15pt - rad, circle(radius: rad, fill: _mj-paper, stroke: 1.3pt + color))
  }
  // 連結棒
  place(dx: 5pt, dy: 15pt, line(length: 8pt, stroke: 1pt + _mj-red))
})

// 進捗：蒸気機関車が線路を走る（煙突から煙）
#let _mj-progress(r, accent) = layout(size => {
  let x0 = _mj-frame + 16pt
  let L = size.width - 2 * x0
  let y = size.height - _mj-frame - 14pt
  // 線路（2 本のレールと枕木）
  place(dx: x0, dy: y, line(length: L, stroke: .8pt + _mj-sub))
  place(dx: x0, dy: y + 3pt, line(length: L, stroke: .8pt + _mj-sub))
  for i in range(int(L / 8pt)) {
    place(dx: x0 + i * 8pt, dy: y - 1pt, line(end: (0pt, 5pt), stroke: 1pt + _mj-sub.transparentize(40%)))
  }
  let x = x0 + calc.max(0pt, L * r - 30pt)
  // 煙（煙突から後ろへたなびく）
  let rr = _rand(12, seed: 3)
  for k in range(4) {
    let rad = 2.2pt + k * 1.2pt
    place(dx: x + 21pt - k * 8pt - rad, dy: y - 21pt - k * 2pt - rr.at(k) * 1.5pt - rad, circle(radius: rad, fill: _mj-sub.transparentize(50% + k * 12%)))
  }
  place(dx: x, dy: y - 18pt, _locomotive())
})

#let Meiji-page-setter(footer: none, body) = {
  set page(
    fill: gradient.radial(_mj-paper.lighten(20%), _mj-paper, _mj-paper.darken(6%), radius: 95%),
    background: _mj-background,
    margin: (bottom: 44pt),
    footer: text(10pt, fill: _mj-sub, footer),
  )
  set text(fill: _mj-ink)
  body
}

// 板：生成りの紙に太細の二重罫，四隅に朱の唐草
#let _mj-popup(body, title: none, icon: none, width: auto, accent: _mj-red, fill: auto, stroke: auto) = {
  let card = block(width: width, spacing: 0pt, inset: (x: 22pt, y: 16pt),
    fill: if fill == auto { _mj-paper.lighten(35%) } else { fill },
    stroke: if stroke == auto { 2pt + _mj-ink } else { stroke },
    _pp-text(body, title, icon, ink: _mj-ink,
      head-fmt: t => [#text(fill: _mj-red, "◆") #h(.2em) #text(weight: 700, fill: _mj-ink, t)],
      rule: .5pt + _mj-sub))
  let deco = s => {
    place(dx: 4pt, dy: 4pt, rect(width: s.width - 8pt, height: s.height - 8pt, stroke: .5pt + _mj-ink))
    for (x, y, a) in ((7pt, 7pt, 0deg), (s.width - 7pt, 7pt, 90deg), (s.width - 7pt, s.height - 7pt, 180deg), (7pt, s.height - 7pt, 270deg)) {
      place(dx: x, dy: y, rotate(a, origin: top + left, _mj-curl(size: 10pt)))
    }
  }
  _with-shadow(card, dx: 3pt, dy: 4pt, radius: 0pt, fill: _mj-ink.transparentize(78%), over: deco)
}

#let _mj-caution(content, icon: auto, width: auto, accent: _mj-red, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, _mj-paper.lighten(35%)), stroke: _or(stroke, 1.2pt + _mj-ink), inset: 2pt,
  box(stroke: .4pt + _mj-ink, inset: (x: 8pt, y: 4pt), width: if width == auto { auto } else { 100% },
    _ct(content, _ct-mark(icon, text(fill: _mj-red)[◆]), ink: _mj-ink)))

#let Meiji = (
  caution_theme: _mj-caution,
  popup_theme: _mj-popup,
  slide_theme: Meiji-header_slide,
  title_theme: Meiji-title_slide,
  page_theme: Meiji-page-setter,
  default-color: _mj-ink.lighten(15%),
  emph-color: _mj-paper,
  accent-color: _mj-red,
  progress_theme: _mj-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _mj-paper.lighten(30%),
    stroke: 1pt + _mj-ink,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    stack(dir: ltr, spacing: 5pt, box(width: 3pt, height: .8em, fill: _mj-red), text(size: .8em, weight: 700, fill: _mj-ink, body)),
  ),
)

// ---- Showa（昭和レトロ：三本線，ブラウン管テレビ，ホーロー看板，カセット） ----

#let _sw-cream = rgb("fbf3e0")
#let _sw-orange = rgb("e8772e")
#let _sw-mustard = rgb("e3b23c")
#let _sw-brown = rgb("7a4b2a")
#let _sw-ink = rgb("3a2a20")
#let _sw-navy = rgb("1f3a5f")

// 橙・からし・こげ茶の三本線
#let _sw-stripes(len, t: 3pt, gap: 1.5pt) = box(width: len, height: 3 * t + 2 * gap, {
  for (i, c) in (_sw-orange, _sw-mustard, _sw-brown).enumerate() {
    place(dy: i * (t + gap), rect(width: len, height: t, fill: c))
  }
})

// ブラウン管テレビ（画面に番号）
#let _sw-tv(now, end) = box(width: 52pt, height: 46pt, {
  // アンテナ
  place(line(start: (26pt, 9pt), end: (17pt, 0pt), stroke: 1.2pt + _sw-ink))
  place(line(start: (26pt, 9pt), end: (36pt, 1pt), stroke: 1.2pt + _sw-ink))
  place(dx: 15.5pt, dy: -1.5pt, circle(radius: 1.6pt, fill: _sw-ink))
  place(dx: 34.5pt, dy: -.5pt, circle(radius: 1.6pt, fill: _sw-ink))
  // 本体（木目調）
  place(dy: 9pt, rect(width: 52pt, height: 34pt, radius: 5pt, fill: gradient.linear(_sw-brown.lighten(10%), _sw-brown.darken(10%), angle: 90deg)))
  // 画面
  place(dx: 4pt, dy: 13pt, rect(width: 34pt, height: 26pt, radius: 7pt, fill: gradient.radial(rgb("e9f1e4"), rgb("b9c9b4")), stroke: 1.5pt + _sw-ink))
  place(dx: 4pt, dy: 17pt, box(width: 34pt, align(center, {
    set text(fill: _sw-ink, weight: 700)
    text(size: 12pt)[#now]
    text(size: 7pt)[/#end]
  })))
  // つまみ
  place(dx: 42pt, dy: 15pt, circle(radius: 3.5pt, fill: _sw-mustard, stroke: 1pt + _sw-ink))
  place(dx: 42pt, dy: 25pt, circle(radius: 3.5pt, fill: _sw-orange, stroke: 1pt + _sw-ink))
  place(dx: 42.5pt, dy: 34pt, rect(width: 6pt, height: 1.5pt, fill: _sw-ink))
  // 脚
  place(dx: 9pt, dy: 43pt, rect(width: 4pt, height: 3pt, fill: _sw-ink))
  place(dx: 39pt, dy: 43pt, rect(width: 4pt, height: 3pt, fill: _sw-ink))
})

#let Showa-header_slide(title, now: 0, end: 0, color: _sw-orange, tcolor: _sw-cream, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _sw-brown,
  current-headings: current-headings,
  title-fmt: t => text(size: 1.15em, fill: _sw-ink, t),
  number-fmt: (now, end) => box(width: 56pt),
  rule: () => layout(s => place(dy: -1pt, _sw-stripes(s.width + 2 * _bleed))),
  badge: _sw-tv,
)

// ホーロー看板（紺地にクリーム，四隅にリベット）
#let _sw-enamel(body) = box({
  block(
    fill: _sw-navy,
    radius: 12pt,
    inset: 6pt,
    spacing: 0pt,
    block(stroke: 2pt + _sw-cream, radius: 8pt, inset: (x: 26pt, y: 14pt), spacing: 0pt, text(fill: _sw-cream, body)),
  )
  for (ax, dx) in ((left, 3pt), (right, -3pt)) {
    for (ay, dy) in ((top, 3pt), (bottom, -3pt)) {
      place(ax + ay, dx: dx, dy: dy, circle(radius: 2pt, fill: rgb("c9c2b2"), stroke: .6pt + _sw-ink))
    }
  }
})

#let Showa-title_slide(color: _sw-orange, tcolor: _sw-cream, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(spacing: 14pt, _sw-enamel(t), box(width: 55%, layout(sz => _sw-stripes(sz.width, t: 4pt)))),
  top: 0em,
)

// 進捗：右下のカセットテープ．テープが左のリールから右へ巻き取られていく
#let _sw-progress(r, accent) = layout(size => {
  let (w, h) = (50pt, 31pt)
  let x = size.width - w - 14pt
  let y = size.height - h - 3pt
  place(dx: x, dy: y, box(width: w, height: h, {
    place(rect(width: w, height: h, radius: 3pt, fill: rgb("2b2b2b")))
    // ラベル（三本線入り）
    place(dx: 3pt, dy: 3pt, rect(width: w - 6pt, height: h - 9pt, radius: 2pt, fill: _sw-cream))
    place(dx: 3pt, dy: 5pt, _sw-stripes(w - 6pt, t: 1.4pt, gap: .6pt))
    // 窓
    place(dx: 10pt, dy: 12pt, rect(width: w - 20pt, height: 9pt, radius: 4.5pt, fill: rgb("3b3b3b")))
    // リール（テープの巻き量）
    let (rmin, rmax) = (2.2pt, 6pt)
    let left = rmin + (rmax - rmin) * (1 - r)
    let right = rmin + (rmax - rmin) * r
    for (cx, rad) in ((15pt, left), (w - 15pt, right)) {
      place(dx: cx - rad, dy: 16.5pt - rad, circle(radius: rad, fill: _sw-brown.darken(30%)))
      place(dx: cx - 1.8pt, dy: 16.5pt - 1.8pt, circle(radius: 1.8pt, fill: white))
    }
    // 下の台形
    place(dx: 12pt, dy: h - 6pt, polygon(fill: rgb("444444"), (0pt, 0pt), (w - 24pt, 0pt), (w - 26pt, 6pt), (2pt, 6pt)))
  }))
})

#let Showa-page-setter(footer: none, body) = {
  set page(
    fill: _sw-cream,
    footer: text(10pt, fill: _sw-brown, footer),
  )
  set text(fill: _sw-ink)
  body
}

// 板：ホーロー看板（紺地にクリームの縁，四隅のびょう）
#let _sw-popup(body, title: none, icon: none, width: auto, accent: _sw-orange, fill: auto, stroke: auto) = {
  let inner = block(width: 100%, spacing: 0pt, radius: 7pt, inset: (x: 16pt, y: 12pt),
    stroke: if stroke == auto { 2pt + _sw-cream } else { stroke },
    _pp-text(body, title, icon, ink: _sw-cream, head: _sw-mustard))
  let card = block(width: width, spacing: 0pt, radius: 11pt, inset: 6pt,
    fill: if fill == auto { _sw-navy } else { fill }, inner)
  let deco = s => {
    for (x, y) in ((5pt, 5pt), (s.width - 9pt, 5pt), (5pt, s.height - 9pt), (s.width - 9pt, s.height - 9pt)) {
      place(dx: x - 1pt, dy: y - 1pt, circle(radius: 2.5pt, fill: rgb("c9c2b2"), stroke: .6pt + _sw-ink))
    }
    // 下端の三本線
    place(dx: 18pt, dy: s.height - 4.5pt, _sw-stripes(calc.min(120pt, s.width * .4), t: 1.5pt, gap: .8pt))
  }
  _with-shadow(card, dx: 3pt, dy: 4pt, radius: 11pt, fill: _sw-ink.transparentize(60%), over: deco)
}

// 小さなホーロー札
#let _sw-caution(content, icon: auto, width: auto, accent: _sw-orange, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, _sw-navy), radius: 7pt, inset: 3pt,
  box(stroke: _or(stroke, 1.2pt + _sw-cream), radius: 5pt, inset: (x: 9pt, y: 4pt), width: if width == auto { auto } else { 100% },
    _ct(content, _ct-mark(icon, text(fill: _sw-mustard)[●]), ink: _sw-cream)))

#let Showa = (
  caution_theme: _sw-caution,
  popup_theme: _sw-popup,
  slide_theme: Showa-header_slide,
  title_theme: Showa-title_slide,
  page_theme: Showa-page-setter,
  default-color: rgb("c7612a"),
  emph-color: _sw-cream,
  accent-color: _sw-orange,
  progress_theme: _sw-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _sw-orange,
    stroke: 1.5pt + _sw-brown,
    radius: 20pt,
    inset: (x: .7em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: _sw-cream, body),
  ),
)

// ---- Cyber（近未来：ネオン，グリッド，計器風の表示） ----------------

#let _cy-bg = rgb("070b16")
#let _cy-cyan = rgb("00e5ff")
#let _cy-mag = rgb("ff2bd6")
#let _cy-text = rgb("d8f3ff")
#let _cy-mono = ("DejaVu Sans Mono",)

#let _pad2(n) = if type(n) == int and n < 10 { "0" + str(n) } else { str(n) }

// 四隅のカギ括弧（照準のような枠）
#let _cy-brackets(w, h, len: 8pt, color: _cy-cyan, t: 1.5pt) = {
  let st = (paint: color, thickness: t, cap: "square")
  place(curve(stroke: st, curve.move((0pt, len)), curve.line((0pt, 0pt)), curve.line((len, 0pt))))
  place(curve(stroke: st, curve.move((w - len, 0pt)), curve.line((w, 0pt)), curve.line((w, len))))
  place(curve(stroke: st, curve.move((0pt, h - len)), curve.line((0pt, h)), curve.line((len, h))))
  place(curve(stroke: st, curve.move((w - len, h)), curve.line((w, h)), curve.line((w, h - len))))
}

// 中身を囲むカギ括弧付きの箱
#let _cy-frame(body, inset: (x: 8pt, y: 4pt), len: 8pt, color: _cy-cyan) = box(context {
  let b = box(inset: inset, body)
  let m = measure(b)
  box(width: m.width, height: m.height, { place(b); _cy-brackets(m.width, m.height, len: len, color: color) })
})

#let Cyber-header_slide(title, now: 0, end: 0, color: _cy-cyan, tcolor: _cy-bg, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _cy-cyan,
  current-headings: current-headings,
  mark: _ => { text(font: _cy-mono, weight: 700, fill: _cy-mag, "#"); h(.3em) },
  title-fmt: t => _cy-frame(text(size: 1.05em, fill: _cy-text, t)),
  number-fmt: (now, end) => text(font: _cy-mono, size: .6em, fill: _cy-cyan)[#_pad2(now)#text(fill: _cy-mag)[/]#_pad2(end)],
  // ネオンの線：シアンの光の帯に，左端だけマゼンタ
  rule: () => layout(s => {
    let L = s.width + 2 * _bleed
    place(dy: -2pt, rect(width: L, height: 5pt, fill: _cy-cyan.transparentize(85%)))
    place(line(length: L, stroke: 1.2pt + _cy-cyan))
    place(dx: _bleed, dy: -1.5pt, rect(width: 60pt, height: 3pt, fill: _cy-mag))
  }),
)

#let Cyber-title_slide(color: _cy-cyan, tcolor: _cy-bg, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 12pt,
    text(font: _cy-mono, size: .35em, fill: _cy-mag)[>> PRESENTATION LOADED],
    _cy-frame(text(fill: _cy-text, t), inset: (x: 22pt, y: 12pt), len: 16pt),
    text(font: _cy-mono, size: .3em, fill: _cy-cyan.transparentize(30%), "SYS.READY //"),
  ),
  top: 0em,
)

#let _cy-background = block(width: 100%, height: 100%, align(top + left, layout(size => {
  let (W, H) = (size.width, size.height)
  // 方眼のグリッド
  let g = 24pt
  for i in range(int(W / g) + 1) { place(dx: i * g, line(end: (0pt, H), stroke: .4pt + _cy-cyan.transparentize(90%))) }
  for j in range(int(H / g) + 1) { place(dy: j * g, line(length: W, stroke: .4pt + _cy-cyan.transparentize(90%))) }
  // 画面の四隅の照準
  place(dx: 6pt, dy: 6pt, _cy-brackets(W - 12pt, H - 12pt, len: 18pt, color: _cy-cyan.transparentize(40%), t: 1.2pt))
})))

// 進捗：下端のネオンのバーと LOADING 表示
#let _cy-progress(r, accent) = layout(size => {
  let x0 = 20pt
  let L = size.width - 150pt
  let y = size.height - 15pt
  place(dx: x0, dy: y, rect(width: L, height: 5pt, stroke: .8pt + _cy-cyan.transparentize(30%)))
  place(dx: x0 + 1.5pt, dy: y + 1.5pt, rect(width: (L - 3pt) * r, height: 2pt, fill: gradient.linear(_cy-cyan, _cy-mag)))
  let label = if r >= 1 { "COMPLETE" } else { "LOADING" }
  place(dx: x0 + L + 10pt, dy: y - 3pt, text(font: _cy-mono, size: 8pt, fill: _cy-cyan)[#label #text(fill: _cy-mag)[#calc.round(r * 100)%]])
})

#let Cyber-page-setter(footer: none, body) = {
  set page(
    fill: gradient.linear(_cy-bg, rgb("0b1530"), angle: 90deg),
    background: _cy-background,
    footer: text(10pt, fill: _cy-cyan, footer),
  )
  set text(fill: _cy-text)
  body
}

// 板：角だけ光る枠のウィンドウと，等幅の見出し
#let _cy-popup(body, title: none, icon: none, width: auto, accent: _cy-cyan, fill: auto, stroke: auto) = {
  let card = block(
    width: width,
    fill: if fill == auto { _cy-bg.transparentize(4%) } else { fill },
    stroke: if stroke == auto { .8pt + _cy-cyan.transparentize(55%) } else { stroke },
    spacing: 0pt, inset: (x: 16pt, y: 13pt),
    {
      set align(left)
      set par(first-line-indent: 0em)
      set text(fill: _cy-text)
      block(spacing: .6em, {
        text(font: _cy-mono, size: .7em, weight: 700, fill: _cy-mag)[>>#h(.4em)]
        if title != none or icon != none {
          text(weight: 700, fill: _cy-mag)[#if icon != none [#icon #h(.3em)]#title]
        } else { text(font: _cy-mono, size: .7em, weight: 700, fill: _cy-mag)[NOTE] }
      })
      body
    },
  )
  // 外側の淡い光
  let glow = s => {
    place(dx: -5pt, dy: -5pt, rect(width: s.width + 10pt, height: s.height + 10pt, radius: 3pt, fill: _cy-cyan.transparentize(90%)))
    place(dx: -2pt, dy: -2pt, rect(width: s.width + 4pt, height: s.height + 4pt, radius: 2pt, fill: _cy-cyan.transparentize(84%)))
  }
  // 四隅の L 字
  let corners = s => {
    let L = 10pt
    let st = (paint: _cy-cyan, thickness: 2pt, cap: "square")
    for (x, y, sx, sy) in ((0pt, 0pt, 1, 1), (s.width, 0pt, -1, 1), (0pt, s.height, 1, -1), (s.width, s.height, -1, -1)) {
      place(line(start: (x, y), end: (x + sx * L, y), stroke: st))
      place(line(start: (x, y), end: (x, y + sy * L), stroke: st))
    }
    // 右下に小さな状態表示
    place(dx: s.width - 46pt, dy: s.height - 9pt, text(font: _cy-mono, size: 6pt, fill: _cy-cyan.transparentize(30%))[SYS.INFO])
  }
  _with-shadow(card, fill: none, under: glow, over: corners)
}

// 隅の注意書き：等幅の小さなログ行（[!] WARN）
#let _cy-caution(content, icon: auto, width: auto, accent: _cy-mag, fill: auto, stroke: auto) = {
  let tag = if icon == auto { text(font: _cy-mono, weight: 700, fill: _cy-mag)[\[!\] WARN] } else if icon == none { none } else { text(fill: _cy-mag, icon) }
  box(width: width,
    fill: if fill == auto { _cy-bg.transparentize(10%) } else { fill },
    stroke: if stroke == auto { (left: 2.5pt + _cy-mag, rest: .6pt + _cy-cyan.transparentize(55%)) } else { stroke },
    inset: (x: 8pt, y: 5pt), {
      set align(left)
      set text(size: .75em, fill: _cy-text)
      if tag != none [#text(size: .9em, tag) #h(.4em)]
      text(font: _cy-mono, size: .9em, fill: _cy-cyan)[>#h(.3em)]
      content
      text(font: _cy-mono, fill: _cy-cyan)[\_]
    })
}

#let Cyber = (
  caution_theme: _cy-caution,
  popup_theme: _cy-popup,
  slide_theme: Cyber-header_slide,
  title_theme: Cyber-title_slide,
  page_theme: Cyber-page-setter,
  default-color: rgb("00c8e0"),
  emph-color: _cy-bg,
  accent-color: _cy-mag,
  box-fill: rgb("0b1530").transparentize(20%),
  progress_theme: _cy-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _cy-cyan.transparentize(88%),
    stroke: 1pt + _cy-cyan,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(font: _cy-mono, size: .7em, weight: 700, fill: _cy-cyan)[\[#body\]],
  ),
)

// ---- Space（宇宙：星，星雲，軌道，地球から月へ） --------------------

#let _sp-bg = rgb("05061a")
#let _sp-blue = rgb("8ab4ff")
#let _sp-text = rgb("eef2ff")

// 輪のある惑星（半径 rad．中に body）
#let _sp-planet(rad, body: none) = box(width: rad * 3, height: rad * 2.2, {
  let cx = rad * 1.5
  let cy = rad * 1.1
  // 輪の奥側
  place(dx: cx - rad * 1.45, dy: cy - rad * .35, ellipse(width: rad * 2.9, height: rad * .7, stroke: 1.4pt + rgb("f3c77a").transparentize(30%)))
  place(dx: cx - rad, dy: cy - rad, circle(radius: rad, fill: gradient.radial(rgb("ffb88c"), rgb("c0559b"), rgb("5a2a7a"), center: (35%, 30%))))
  // 輪の手前側（下半分だけ）
  place(dx: cx - rad * 1.45, dy: cy, box(width: rad * 2.9, height: rad * .4, clip: true, place(dy: -rad * .35, ellipse(width: rad * 2.9, height: rad * .7, stroke: 1.4pt + rgb("f3c77a")))))
  if body != none { place(dx: cx - rad, dy: cy - rad, box(width: 2 * rad, height: 2 * rad, align(center + horizon, body))) }
})

// 横から見たロケット（右向き．幅 26pt，高さ 12pt）
#let _sp-rocket() = box(width: 30pt, height: 14pt, {
  // 炎
  place(dx: 0pt, dy: 4pt, polygon(fill: gradient.linear(rgb("ffd23f"), rgb("ff6b35")), (0pt, 3pt), (7pt, 0pt), (7pt, 6pt)))
  // 胴体と先端
  place(dx: 6pt, dy: 3pt, rect(width: 16pt, height: 8pt, radius: (left: 2pt), fill: rgb("e8ecf4")))
  place(polygon(fill: rgb("e8ecf4"), (22pt, 3pt), (30pt, 7pt), (22pt, 11pt)))
  // 窓と翼
  place(dx: 16pt, dy: 5pt, circle(radius: 2pt, fill: rgb("4cc9f0"), stroke: .8pt + rgb("2b3a8f")))
  place(polygon(fill: rgb("e63946"), (7pt, 3pt), (12pt, 3pt), (8pt, 0pt), (6pt, 0pt)))
  place(polygon(fill: rgb("e63946"), (7pt, 11pt), (12pt, 11pt), (8pt, 14pt), (6pt, 14pt)))
})

#let Space-header_slide(title, now: 0, end: 0, color: _sp-blue, tcolor: _sp-bg, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _sp-blue,
  current-headings: current-headings,
  // 節の始まりの印：金色の星
  mark: _ => {
    let (R, r) = (.3em, .13em)
    box(baseline: -.06em, width: 2 * R, height: 2 * R, polygon(
      fill: rgb("f3c77a"),
      ..range(10).map(k => {
        let a = -90deg + k * 36deg
        let d = if calc.even(k) { R } else { r }
        (R + d * calc.cos(a), R + d * calc.sin(a))
      }),
    ))
    h(.3em)
  },
  title-fmt: t => text(size: 1.15em, fill: _sp-text, t),
  number-fmt: (now, end) => box(width: 48pt),
  // 軌道のような弧と，その上を回る小さな月
  rule: () => layout(s => {
    let L = s.width + 2 * _bleed
    place(curve(stroke: (paint: _sp-blue.transparentize(30%), thickness: 1.2pt), curve.move((0pt, -4pt)), curve.quad((L / 2, 10pt), (L, -4pt))))
    place(dx: L * .2 - 3pt, dy: -.5pt, circle(radius: 3pt, fill: rgb("d9dde8")))
  }),
  badge: (now, end) => _sp-planet(17pt, body: text(size: 10pt, weight: 700, fill: white)[#now#text(size: 6.5pt)[/#end]]),
)

#let Space-title_slide(color: _sp-blue, tcolor: _sp-bg, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 8pt,
    _sp-planet(18pt),
    text(fill: _sp-text, t),
    box(width: 60%, height: 12pt, layout(s => place(curve(stroke: 1.2pt + _sp-blue.transparentize(30%), curve.move((0pt, 0pt)), curve.quad((s.width / 2, 12pt), (s.width, 0pt)))))),
  ),
  top: 0em,
)

#let _sp-background = block(width: 100%, height: 100%, align(top + left, layout(size => {
  let (W, H) = (size.width, size.height)
  // 星雲
  for (x, y, w, c) in ((.2, .3, 260pt, rgb("6a3fa0")), (.75, .65, 320pt, rgb("1f6f8b")), (.55, .15, 200pt, rgb("a0336a"))) {
    place(dx: x * W - w / 2, dy: y * H - w / 3, ellipse(width: w, height: w * .6, fill: gradient.radial(c.transparentize(80%), c.transparentize(100%))))
  }
  // 星
  let r = _rand(3 * 140, seed: 101)
  for i in range(140) {
    let rad = .3pt + calc.pow(r.at(3 * i + 2), 3) * 1.4pt
    place(dx: r.at(3 * i) * W, dy: r.at(3 * i + 1) * H, circle(radius: rad, fill: white.transparentize(10% + (1 - r.at(3 * i + 2)) * 50%)))
  }
  // きらめく星（十字）
  for i in range(6) {
    let (x, y) = (r.at(6 * i + 1) * W, r.at(6 * i + 4) * H)
    place(dx: x - 4pt, dy: y, line(length: 8pt, stroke: .6pt + white.transparentize(30%)))
    place(dx: x, dy: y - 4pt, line(end: (0pt, 8pt), stroke: .6pt + white.transparentize(30%)))
  }
})))

// 進捗：ロケットが地球から月へ．最後のスライドで月に着く
#let _sp-progress(r, accent) = layout(size => {
  let y = size.height - 16pt
  let (xe, xm) = (24pt, size.width - 34pt)
  // 航路（点線）
  place(dx: xe + 10pt, dy: y, line(length: xm - xe - 20pt, stroke: (paint: _sp-blue.transparentize(50%), thickness: .8pt, dash: "dotted")))
  // 地球
  place(dx: xe - 9pt, dy: y - 9pt, circle(radius: 9pt, fill: gradient.radial(rgb("4cc9f0"), rgb("1d4e89"), center: (35%, 30%))))
  place(dx: xe - 6pt, dy: y - 5pt, ellipse(width: 7pt, height: 4pt, fill: rgb("52b788")))
  place(dx: xe + 1pt, dy: y + 1pt, ellipse(width: 5pt, height: 3pt, fill: rgb("52b788")))
  // 月とクレーター
  place(dx: xm - 7pt, dy: y - 7pt, circle(radius: 7pt, fill: gradient.radial(rgb("f1f1f1"), rgb("a8a8b8"), center: (35%, 30%))))
  place(dx: xm - 3pt, dy: y - 3pt, circle(radius: 1.6pt, fill: rgb("9a9aaa")))
  place(dx: xm + 1pt, dy: y + 1pt, circle(radius: 1.1pt, fill: rgb("9a9aaa")))
  // ロケット
  let x = xe + 10pt + (xm - xe - 46pt) * r
  place(dx: x, dy: y - 7pt, _sp-rocket())
})

#let Space-page-setter(footer: none, body) = {
  set page(
    fill: gradient.radial(rgb("1a1f4a"), _sp-bg, radius: 100%),
    background: _sp-background,
    footer: text(10pt, fill: _sp-blue, footer),
  )
  set text(fill: _sp-text)
  body
}

// 板：宇宙船の通信ウィンドウ（半透明の紺，細い枠，受信中の表示）
#let _sp-popup(body, title: none, icon: none, width: auto, accent: _sp-blue, fill: auto, stroke: auto) = {
  let card = block(width: width, spacing: 0pt, radius: 10pt, clip: true,
    fill: if fill == auto { _sp-bg.lighten(6%).transparentize(8%) } else { fill },
    stroke: if stroke == auto { 1pt + _sp-blue.transparentize(30%) } else { stroke }, {
      block(width: 100%, spacing: 0pt, fill: _sp-blue.transparentize(85%), inset: (x: 14pt, y: .4em),
        align(left, {
          box(baseline: -.15em, circle(radius: .22em, fill: rgb("7dffb0")))
          h(.45em)
          text(size: .8em, weight: 700, fill: _sp-blue, tracking: .08em)[#if icon != none [#icon #h(.3em)]#if title != none { title } else [TRANSMISSION]]
        }))
      block(width: 100%, spacing: 0pt, inset: (x: 14pt, y: 12pt), _pp-text(body, none, none, ink: _sp-text, head: _sp-blue))
    })
  let deco = s => place(dx: s.width - 26pt, dy: -12pt, _sp-planet(8pt))
  _with-shadow(card, dx: 0pt, dy: 0pt, radius: 10pt, fill: none,
    under: s => place(dx: -4pt, dy: -4pt, rect(width: s.width + 8pt, height: s.height + 8pt, radius: 13pt, fill: _sp-blue.transparentize(88%))),
    over: deco)
}

// 通信ランプ付きの小窓
#let _sp-caution(content, icon: auto, width: auto, accent: _sp-blue, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, _sp-bg.lighten(6%).transparentize(10%)), stroke: _or(stroke, .8pt + _sp-blue.transparentize(30%)), radius: 8pt, inset: (x: 9pt, y: 5pt),
  _ct(content, _ct-mark(icon, box(baseline: -.1em, circle(radius: .25em, fill: rgb("7dffb0"), stroke: 1.5pt + rgb("7dffb0").transparentize(70%)))), ink: _sp-text, gap: .45em))

#let Space = (
  caution_theme: _sp-caution,
  popup_theme: _sp-popup,
  slide_theme: Space-header_slide,
  title_theme: Space-title_slide,
  page_theme: Space-page-setter,
  default-color: _sp-blue,
  emph-color: _sp-bg,
  box-fill: rgb("0b0f2e").transparentize(20%),
  progress_theme: _sp-progress,
  button_theme: (body, color, tcolor) => box(
    fill: rgb("2b3a8f"),
    stroke: 1pt + _sp-blue,
    radius: 20pt,
    inset: (x: .7em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: white, body),
  ),
)

// ---- Oshogatsu（お正月：紅白と金，水引，扇，凧揚げ） ----------------

#let _os-red = rgb("c8102e")
#let _os-gold = rgb("c9a24a")
#let _os-ink = rgb("2b1d16")
#let _os-paper = rgb("fbf6ea")

// 水引のような線（紅・金・紅）
#let _mizuhiki(len) = box(width: len, height: 8pt, {
  for (i, c) in (_os-red, _os-gold, _os-red).enumerate() {
    place(dy: i * 3pt, line(length: len, stroke: (paint: c, thickness: 1.5pt, cap: "round")))
  }
})

// 扇（中心角 140°，半径 rad）．骨と紅から金へのぼかし
#let _sensu(rad) = box(width: 2 * rad, height: rad + 4pt, {
  let n = 24
  let a0 = 200deg
  let a1 = 340deg
  let pt(a, rr) = (rad + rr * calc.cos(a), rad + 2pt + rr * calc.sin(a))
  let outer = range(n + 1).map(i => pt(a0 + (a1 - a0) * i / n, rad))
  let inner = range(n + 1).rev().map(i => pt(a0 + (a1 - a0) * i / n, rad * .35))
  place(polygon(fill: gradient.linear(_os-red, _os-gold, angle: 90deg), stroke: 1pt + _os-gold.darken(20%), ..outer, ..inner))
  for k in range(9) {
    let a = a0 + (a1 - a0) * k / 8
    place(line(start: pt(a, rad * .35), end: pt(a, rad), stroke: .6pt + _os-paper.transparentize(40%)))
  }
  // 要（かなめ）
  place(dx: rad - 2.5pt, dy: rad - .5pt, circle(radius: 2.5pt, fill: _os-ink))
})

// 梅の花（5 枚の花びら）
#let _ume(r: 4pt, color: _os-red) = box(width: 4 * r, height: 4 * r, {
  for k in range(5) {
    let a = -90deg + k * 72deg
    place(dx: 2 * r + 1.1 * r * calc.cos(a) - r, dy: 2 * r + 1.1 * r * calc.sin(a) - r, circle(radius: r, fill: color))
  }
  place(dx: 2 * r - r * .45, dy: 2 * r - r * .45, circle(radius: r * .45, fill: _os-gold))
})

#let Oshogatsu-header_slide(title, now: 0, end: 0, color: _os-red, tcolor: white, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _os-red,
  current-headings: current-headings,
  title-fmt: t => text(size: 1.15em, fill: _os-ink, t),
  number-fmt: (now, end) => box(
    fill: _os-red,
    stroke: 1pt + _os-gold,
    radius: 3pt,
    inset: (x: 8pt, y: 4pt),
    text(size: .6em, fill: white)[#now / #end],
  ),
  rule: () => layout(s => place(dy: -3pt, _mizuhiki(s.width + 2 * _bleed))),
)

#let Oshogatsu-title_slide(color: _os-red, tcolor: white, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 10pt,
    _sensu(46pt),
    stack(dir: ltr, spacing: 14pt, _ume(), text(fill: _os-ink, t), _ume(color: rgb("f4a6b8"))),
    box(width: 55%, layout(s => _mizuhiki(s.width))),
  ),
  top: 0em,
)

// 背景：金箔を散らす
#let _os-background = block(width: 100%, height: 100%, align(top + left, layout(size => {
  let (W, H) = (size.width, size.height)
  let r = _rand(4 * 45, seed: 88)
  for i in range(45) {
    let s = 2pt + r.at(4 * i + 2) * 5pt
    place(dx: r.at(4 * i) * W, dy: r.at(4 * i + 1) * H, rotate(r.at(4 * i + 3) * 90deg, rect(width: s, height: s * .8, fill: _os-gold.transparentize(55%))))
  }
})))

// 進捗：凧が少しずつ高く揚がっていく（糸は左下から）
#let _os-progress(r, accent) = layout(size => {
  let (ax, ay) = (22pt, size.height - 6pt)
  let x = 60pt + (size.width - 120pt) * r
  let y = size.height - 18pt - 30pt * r
  place(curve(stroke: .7pt + _os-ink.transparentize(30%), curve.move((ax, ay)), curve.quad(((ax + x) / 2, ay - 2pt), (x, y + 11pt))))
  // 凧本体（菱形）と尾
  place(dx: x - 11pt, dy: y - 11pt, rotate(45deg, rect(width: 16pt, height: 16pt, fill: _os-red, stroke: 1.2pt + _os-gold)))
  place(dx: x - 3.5pt, dy: y - 3.5pt, circle(radius: 3.5pt, fill: white))
  place(curve(stroke: (paint: _os-gold, thickness: 1.2pt), curve.move((x, y + 11pt)), curve.quad((x - 8pt, y + 18pt), (x - 3pt, y + 26pt))))
})

#let Oshogatsu-page-setter(footer: none, body) = {
  set page(fill: _os-paper, background: _os-background, footer: text(10pt, fill: _os-red, footer))
  set text(fill: _os-ink)
  body
}

// 板：紅白の熨斗紙．上に紅の帯と金の水引
#let _os-popup(body, title: none, icon: none, width: auto, accent: _os-red, fill: auto, stroke: auto) = {
  let card = block(width: width, spacing: 0pt, clip: true,
    fill: if fill == auto { _os-paper.lighten(40%) } else { fill },
    stroke: if stroke == auto { 1pt + _os-gold } else { stroke }, {
      block(width: 100%, height: 7pt, spacing: 0pt, fill: _os-red)
      block(width: 100%, spacing: 0pt, inset: (x: 18pt, top: 22pt, bottom: 13pt),
        _pp-text(body, title, icon, ink: _os-ink, head: _os-red, rule: .6pt + _os-gold))
    })
  // 水引：金の 3 本線と結び目
  let knot = s => {
    for (k, c) in ((0, _os-gold), (1, _os-red.lighten(20%)), (2, _os-gold)) {
      place(dy: 8.5pt + k * 2.4pt, line(length: s.width, stroke: 1.3pt + c))
    }
    // 結び目（あわじ結び風の二つの輪と，左右に流れる端）
    place(dx: s.width / 2 - 20pt, dy: -2pt, box(width: 40pt, height: 24pt, {
      place(dx: 4pt, dy: 2pt, ellipse(width: 18pt, height: 20pt, stroke: 2.2pt + _os-gold))
      place(dx: 18pt, dy: 2pt, ellipse(width: 18pt, height: 20pt, stroke: 2.2pt + _os-gold))
      place(dx: 14pt, dy: 7pt, ellipse(width: 12pt, height: 10pt, stroke: 2pt + _os-red.lighten(15%)))
    }))
  }
  _with-shadow(card, dx: 3pt, dy: 4pt, radius: 0pt, fill: _os-ink.transparentize(78%), over: knot)
}

// 白い紙に紅白の水引の帯
#let _os-caution(content, icon: auto, width: auto, accent: _os-red, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, white), stroke: _or(stroke, (left: 5pt + _os-red, rest: .6pt + _os-gold)), inset: (left: 9pt, right: 10pt, y: 5pt),
  _ct(content, _ct-mark(icon, box(baseline: 25%, _ume(r: 2.6pt))), ink: _os-ink))

#let Oshogatsu = (
  caution_theme: _os-caution,
  popup_theme: _os-popup,
  slide_theme: Oshogatsu-header_slide,
  title_theme: Oshogatsu-title_slide,
  page_theme: Oshogatsu-page-setter,
  default-color: _os-red,
  emph-color: white,
  progress_theme: _os-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _os-red,
    stroke: 1.2pt + _os-gold,
    radius: 4pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: white, body),
  ),
)

// ---- Chocolate（チョコレート：垂れるチョコ，板チョコ，食べられていく） ----

#let _ch-milk = rgb("7b4a2e")
#let _ch-dark = rgb("3b2214")
#let _ch-cream = rgb("fff1df")
#let _ch-pink = rgb("f6a5c0")

// 板チョコの一片（立体感：左上が明るく，右下が暗い）
#let _ch-piece(w, h, color: _ch-dark) = box(width: w, height: h, {
  place(rect(width: w, height: h, radius: 1.5pt, fill: color))
  place(dx: 1.2pt, dy: 1.2pt, rect(width: w - 2.4pt, height: h - 2.4pt, radius: 1pt, fill: gradient.linear(color.lighten(18%), color, color.darken(15%), angle: 45deg)))
})

// とろりと垂れるチョコの線
#let _ch-drip(len, seed: 5) = box(width: len, height: 18pt, {
  place(rect(width: len, height: 6pt, fill: _ch-dark))
  let r = _rand(200, seed: seed)
  let x = 6pt
  let i = 0
  while x < len - 8pt {
    let w = 5pt + r.at(calc.rem(2 * i, 200)) * 5pt
    let h = 3pt + calc.pow(r.at(calc.rem(2 * i + 1, 200)), 2) * 11pt
    place(dx: x, dy: 3pt, rect(width: w, height: h + 3pt, radius: (bottom: w / 2), fill: _ch-dark))
    // つや
    place(dx: x + w * .25, dy: 4pt, rect(width: 1.2pt, height: h * .6, radius: .6pt, fill: white.transparentize(75%)))
    x += w + 8pt + r.at(calc.rem(3 * i + 7, 200)) * 18pt
    i += 1
  }
})

#let Chocolate-header_slide(title, now: 0, end: 0, color: _ch-cream, tcolor: _ch-dark, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _ch-cream,
  current-headings: current-headings,
  title-fmt: t => text(size: 1.15em, fill: _ch-cream, t),
  // 番号：チョコの一片の上に
  number-fmt: (now, end) => box(width: 50pt, height: 22pt, {
    place(_ch-piece(50pt, 22pt))
    place(box(width: 50pt, height: 22pt, align(center + horizon, text(size: .55em, fill: _ch-cream)[#now / #end])))
  }),
  rule: () => layout(s => place(dy: -3pt, _ch-drip(s.width + 2 * _bleed))),
)

#let Chocolate-title_slide(color: _ch-cream, tcolor: _ch-dark, ..args) = _title-slide(
  .._title-args(args),
  // 溝を刻んだ板チョコのパネルにタイトル
  title-fmt: t => box(width: 80%, height: 90pt, {
    let (cols, rows) = (6, 2)
    layout(s => {
      let w = s.width / cols
      let h = 90pt / rows
      for i in range(cols) {
        for j in range(rows) { place(dx: i * w, dy: j * h, _ch-piece(w, h)) }
      }
    })
    place(center + horizon, text(fill: _ch-cream, t))
    // ピンクのリボン（帯）
    place(left + horizon, dx: -12pt, rect(width: 10pt, height: 90pt + 10pt, fill: _ch-pink))
  }),
  top: 0em,
)

// 進捗：下端の板チョコが左から一片ずつ食べられ，包み紙（銀紙）だけが残る
#let _ch-progress(r, accent) = layout(size => {
  let n = 14
  let (w, h) = (20pt, 13pt)
  let x0 = (size.width - n * w) / 2
  let y = size.height - h - 5pt
  let eaten = calc.round(n * r)
  let foil = gradient.linear(rgb("e9ecef"), rgb("b8bec6"), rgb("f4f6f8"), angle: 30deg)
  for i in range(n) {
    if i < eaten {
      place(dx: x0 + i * w, dy: y, rect(width: w, height: h, fill: foil, stroke: .3pt + rgb("9aa1aa")))
    } else {
      place(dx: x0 + i * w, dy: y, _ch-piece(w, h))
    }
  }
  // かじった跡（境目の一片の左側を丸く欠く）
  if eaten > 0 and eaten < n {
    for (dy, rad) in ((0pt, 2.6pt), (4.2pt, 3pt), (8.6pt, 2.6pt)) {
      place(dx: x0 + eaten * w - rad + 1.5pt, dy: y + dy, circle(radius: rad, fill: rgb("d4d8de")))
    }
  }
})

#let Chocolate-page-setter(footer: none, body) = {
  set page(
    fill: gradient.radial(_ch-milk.lighten(10%), _ch-milk, _ch-milk.darken(15%), radius: 95%),
    footer: text(10pt, fill: _ch-cream, footer),
  )
  set text(fill: _ch-cream)
  body
}

// 板：板チョコ（溝の入ったチョコの上に文字），左端に銀紙
#let _ch-popup(body, title: none, icon: none, width: auto, accent: _ch-pink, fill: auto, stroke: auto) = {
  let card = block(width: width, spacing: 0pt, radius: 4pt, inset: (left: 30pt, right: 16pt, y: 14pt),
    fill: if fill == auto { gradient.linear(_ch-dark.lighten(14%), _ch-dark.lighten(4%), angle: 60deg) } else { fill },
    stroke: if stroke == auto { 1.2pt + _ch-dark.darken(30%) } else { stroke },
    _pp-text(body, title, icon, ink: _ch-cream, head: _ch-pink, rule: 1pt + _ch-milk))
  let deco = s => {
    // 溝（格子）
    let cw = 46pt
    for k in range(1, int(s.width / cw) + 1) {
      if 14pt + k * cw < s.width - 4pt { place(dx: 14pt + k * cw, dy: 3pt, line(end: (0pt, s.height - 6pt), stroke: 1pt + _ch-milk.transparentize(45%))) }
    }
    place(dy: s.height / 2, line(start: (16pt, 0pt), end: (s.width - 3pt, 0pt), stroke: 1pt + _ch-milk.transparentize(55%)))
    // 銀紙と赤い帯
    place(rect(width: 16pt, height: s.height, radius: (left: 4pt), fill: gradient.linear(rgb("e9e9e9"), rgb("b8b8b8"), rgb("f5f5f5"), rgb("a9a9a9"), angle: 90deg)))
    place(dx: 16pt, rect(width: 5pt, height: s.height, fill: rgb("b3262e")))
  }
  _with-shadow(card, dx: 3pt, dy: 5pt, radius: 4pt, fill: black.transparentize(60%), over: deco)
}

#let _ch-caution(content, icon: auto, width: auto, accent: _ch-pink, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, gradient.linear(_ch-dark.lighten(12%), _ch-dark, angle: 60deg)), stroke: _or(stroke, 1.2pt + _ch-pink), radius: 4pt, inset: (x: 9pt, y: 5pt),
  _ct(content, _ct-mark(icon, box(baseline: 20%, _ch-piece(10pt, 8pt, color: _ch-milk))), ink: _ch-cream))

#let Chocolate = (
  caution_theme: _ch-caution,
  popup_theme: _ch-popup,
  slide_theme: Chocolate-header_slide,
  title_theme: Chocolate-title_slide,
  page_theme: Chocolate-page-setter,
  default-color: rgb("f3d9b1"),
  emph-color: _ch-dark,
  accent-color: _ch-pink,
  box-fill: _ch-dark.transparentize(40%),
  progress_theme: _ch-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _ch-dark,
    stroke: 1.2pt + _ch-pink,
    radius: 4pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: _ch-cream, body),
  ),
)

// ---- Notebook（大学ノート：罫線，赤い余白線，リングの穴，鉛筆） ------------

#let _nb-paper = rgb("fdfdf8")
#let _nb-rule = rgb("b9cbe6")
#let _nb-margin = rgb("e57373")
#let _nb-ink = rgb("1d2b53")
#let _nb-blue = rgb("2b4c9b")
#let _nb-left = 58pt   // 赤い余白線の位置

// 鉛筆（右向き．長さ 40pt）
#let _pencil() = box(width: 40pt, height: 7pt, {
  place(dx: 0pt, dy: .5pt, rect(width: 5pt, height: 6pt, radius: (left: 2pt), fill: rgb("f4a6b8")))     // 消しゴム
  place(dx: 5pt, dy: .5pt, rect(width: 4pt, height: 6pt, fill: rgb("b0b6bf")))                          // 金具
  place(dx: 9pt, dy: .5pt, rect(width: 22pt, height: 6pt, fill: gradient.linear(rgb("ffd54f"), rgb("f2b705"), angle: 90deg)))
  place(polygon(fill: rgb("e8c9a0"), (31pt, .5pt), (38pt, 3.5pt), (31pt, 6.5pt)))                       // 削った木
  place(polygon(fill: rgb("3a3a3a"), (36pt, 2.6pt), (40pt, 3.5pt), (36pt, 4.4pt)))                      // 芯
})

#let Notebook-header_slide(title, now: 0, end: 0, color: _nb-blue, tcolor: white, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _nb-blue,
  current-headings: current-headings,
  // 節の始まりの印：赤ペンのチェック
  mark: _ => {
    box(baseline: -.05em, width: .55em, height: .55em, curve(
      stroke: (paint: _nb-margin, thickness: .09em, cap: "round", join: "round"),
      curve.move((.02em, .3em)),
      curve.quad((.12em, .38em), (.2em, .52em)),
      curve.quad((.33em, .2em), (.55em, .02em)),
    ))
    h(.3em)
  },
  title-fmt: t => text(size: 1.15em, fill: _nb-ink, t),
  // ノートの「No.」欄
  number-fmt: (now, end) => text(size: .6em, fill: _nb-ink)[No. #box(width: 2.6em, stroke: (bottom: .8pt + _nb-ink), inset: (bottom: 2pt), align(center)[#now])#h(.3em)#text(size: .8em, fill: _nb-ink.lighten(40%))[\/ #end]],
  // 鉛筆で引いた線
  rule: () => layout(s => place(dx: _nb-left - 20pt, _chalk-line(width: s.width + 2 * _bleed - _nb-left, seed: 77, color: rgb("555555"), thickness: 1.4pt, amp: .6pt, step: 26pt))),
)

#let Notebook-title_slide(color: _nb-blue, tcolor: white, ..args) = _title-slide(
  .._title-args(args),
  // 表紙のラベル
  title-fmt: t => box(
    width: 75%,
    fill: white,
    stroke: 1.5pt + _nb-ink,
    radius: 3pt,
    inset: (x: 18pt, y: 14pt),
    stack(
      spacing: 8pt,
      align(left, text(size: .3em, fill: _nb-ink.lighten(30%))[SUBJECT]),
      text(fill: _nb-ink, t),
      line(length: 100%, stroke: .6pt + _nb-ink),
    ),
  ),
  top: 0em,
)

// 背景：罫線，赤い余白線，リングの穴
#let _nb-background = block(width: 100%, height: 100%, align(top + left, layout(size => {
  let (W, H) = (size.width, size.height)
  for j in range(1, int(H / 24pt)) { place(dy: j * 24pt, line(length: W, stroke: .5pt + _nb-rule)) }
  place(dx: _nb-left, line(end: (0pt, H), stroke: .8pt + _nb-margin))
  for j in range(int(H / 46pt)) {
    let y = 26pt + j * 46pt
    place(dx: 18pt - 6pt, dy: y - 6pt, circle(radius: 6pt, fill: gradient.radial(rgb("d6d6d6"), rgb("eeeeee"), center: (40%, 35%)), stroke: .5pt + rgb("c4c4c4")))
  }
})))

// 進捗：鉛筆が下端に線を引き進める
#let _nb-progress(r, accent) = layout(size => {
  let x0 = _nb-left + 10pt
  let L = size.width - x0 - 30pt
  let y = size.height - 14pt
  if r > 0 { place(dx: x0, dy: y, _chalk-line(width: L * r, seed: 12, color: rgb("4a4a4a"), thickness: 1.3pt, amp: .5pt, step: 20pt)) }
  place(dx: x0 + L * r - 40pt, dy: y - 3.5pt, rotate(-28deg, origin: right + horizon, _pencil()))
})

#let Notebook-page-setter(footer: none, body) = {
  set page(
    fill: _nb-paper,
    background: _nb-background,
    margin: (left: _nb-left + 12pt),
    footer: text(10pt, fill: _nb-ink, footer),
  )
  set text(fill: _nb-ink)
  body
}

// 板：テープで留めた付箋
#let _nb-popup(body, title: none, icon: none, width: auto, accent: _nb-blue, fill: auto, stroke: auto) = {
  let paper = if fill == auto { rgb("fff1a6") } else { fill }
  let card = block(
    width: width, fill: paper, stroke: if stroke == auto { none } else { stroke },
    spacing: 0pt, inset: (x: 16pt, top: 20pt, bottom: 15pt),
    {
      set align(left)
      set par(first-line-indent: 0em)
      set text(fill: _nb-ink)
      if title != none or icon != none {
        block(spacing: .6em, {
          // 見出しと，その長さに合わせた赤ペンの下線
          let t = text(weight: 700, fill: _nb-blue)[#if icon != none [#icon #h(.3em)]#title]
          context {
            let w = measure(t).width + 6pt
            t
            v(-.35em)
            box(width: w, height: 4pt, curve(
              stroke: (paint: _nb-margin, thickness: 1.2pt, cap: "round"),
              curve.move((0pt, 2pt)), curve.quad((w * .25, 0pt), (w * .55, 2.5pt)), curve.quad((w * .8, 4pt), (w, 1.5pt)),
            ))
          }
        })
      }
      body
    },
  )
  // 下に行くほど少し濃い影（紙が反っている感じ）とテープ
  let tape = s => place(dx: s.width / 2 - 32pt, dy: -9pt, rotate(-4deg,
    rect(width: 64pt, height: 18pt, fill: rgb("d9cfb8").transparentize(30%), stroke: .4pt + black.transparentize(85%))))
  rotate(1.4deg, reflow: true, _with-shadow(card, dx: 1pt, dy: 5pt, radius: 0pt, fill: black.transparentize(80%), over: tape))
}

// 隅の注意書き：鉛筆の走り書きに，赤ペンの「※」と波線
#let _nb-caution(content, icon: auto, width: auto, accent: _nb-margin, fill: auto, stroke: auto) = {
  let pencil = rgb("4a4a4a")
  let mark = if icon == auto { text(weight: 700, fill: _nb-margin)[※] } else if icon == none { none } else { text(fill: _nb-margin, icon) }
  let body = box(width: width, inset: (x: 4pt, top: 2pt, bottom: 7pt), {
    set align(left)
    set text(size: .8em, fill: if fill == auto { pencil } else { fill })
    if mark != none [#mark #h(.2em)]
    content
  })
  layout(region => {
    let s = measure(body, width: region.width)
    box(width: s.width, height: s.height, {
      place(body)
      // 下の鉛筆の線と，赤ペンの波線
      place(dx: 2pt, dy: s.height - 4pt, _chalk-line(width: s.width - 4pt, seed: 44, color: pencil, thickness: .8pt, amp: .5pt, step: 14pt))
      let n = calc.max(2, int(s.width / 10pt))
      let st = (paint: if stroke == auto { _nb-margin } else { stroke.paint }, thickness: 1pt, cap: "round")
      place(dx: 2pt, dy: s.height - 1pt, curve(stroke: st, curve.move((0pt, 0pt)),
        ..range(n).map(i => curve.quad(((i + .5) * (s.width - 4pt) / n, if calc.even(i) { -2pt } else { 2pt }), ((i + 1) * (s.width - 4pt) / n, 0pt)))))
    })
  })
}

#let Notebook = (
  caution_theme: _nb-caution,
  popup_theme: _nb-popup,
  slide_theme: Notebook-header_slide,
  title_theme: Notebook-title_slide,
  page_theme: Notebook-page-setter,
  default-color: _nb-blue,
  emph-color: white,
  box-fill: white.transparentize(15%),
  accent-color: _nb-margin.darken(15%),
  progress_theme: _nb-progress,
  button_theme: (body, color, tcolor) => box(
    fill: white,
    stroke: 1.2pt + _nb-blue,
    radius: 3pt,
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: _nb-blue, body),
  ),
)

// ---- Sakura（桜：花びらが舞い，つぼみが開いていく） ----------------------

#let _sk-pink = rgb("f6b6c8")
#let _sk-pink-d = rgb("e07a9a")
#let _sk-rose = rgb("b83b68")
#let _sk-ink = rgb("4a2b35")
#let _sk-branch = rgb("6b4a3a")

// 桜の花（花びら 5 枚の先に切れ込み）
#let _sakura(r: 6pt, color: _sk-pink, center: white, core: .42) = box(width: 4 * r, height: 4 * r, {
  for k in range(5) {
    let a = -90deg + k * 72deg
    let (cx, cy) = (2 * r + 1.05 * r * calc.cos(a), 2 * r + 1.05 * r * calc.sin(a))
    place(dx: cx - r * .8, dy: cy - r, rotate(a + 90deg, ellipse(width: 1.6 * r, height: 2 * r, fill: color)))
    // 花びらの先の切れ込み
    let (tx, ty) = (2 * r + 1.95 * r * calc.cos(a), 2 * r + 1.95 * r * calc.sin(a))
    place(dx: tx - r * .22, dy: ty - r * .22, circle(radius: r * .22, fill: color.lighten(60%)))
  }
  place(dx: 2 * r - r * core, dy: 2 * r - r * core, circle(radius: r * core, fill: center))
})

// つぼみ
#let _sk-bud(r: 4pt) = box(width: 2 * r, height: 3 * r, {
  place(dx: 0pt, dy: r * .4, ellipse(width: 2 * r, height: 2.4 * r, fill: _sk-pink-d))
  place(dx: r * .5, dy: 2.4 * r, polygon(fill: rgb("7a9a5a"), (0pt, 0pt), (r, 0pt), (r * .5, r * .6)))
})

// 枝に花の付いた線
#let _sk-branch-rule(len, seed: 9) = box(width: len, height: 16pt, {
  place(dy: 8pt, curve(stroke: (paint: _sk-branch, thickness: 1.6pt, cap: "round"), curve.move((0pt, 0pt)), curve.quad((len / 2, 3pt), (len, -1pt))))
  let r = _rand(80, seed: seed)
  let n = int(len / 110pt)
  for i in range(n) {
    let x = (i + .2 + r.at(i) * .6) * len / n
    if r.at(i + 40) < .3 {
      place(dx: x - 4pt, dy: -1pt, _sk-bud(r: 3.5pt))
    } else {
      let rr = 4pt + r.at(i + 20) * 2.5pt
      place(dx: x - 2 * rr, dy: 8pt - 2 * rr - 1pt, _sakura(r: rr))
    }
  }
})

#let Sakura-header_slide(title, now: 0, end: 0, color: _sk-rose, tcolor: white, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _sk-rose,
  current-headings: current-headings,
  // 節の始まりの印：小さな桜
  mark: _ => { box(baseline: -1.5pt, _sakura(r: 4.2pt, color: _sk-pink-d, center: _sk-pink.lighten(60%))); h(.2em) },
  title-fmt: t => text(size: 1.15em, fill: _sk-ink, t),
  number-fmt: (now, end) => box(width: 46pt),
  rule: () => layout(s => place(dy: -8pt, _sk-branch-rule(s.width + 2 * _bleed))),
  // 番号は桜の花の真ん中に
  badge: (now, end) => box(width: 48pt, height: 48pt, {
    place(_sakura(r: 12pt, core: .78))
    place(box(width: 48pt, height: 48pt, align(center + horizon, text(size: 8.5pt, weight: 700, fill: _sk-rose)[#now#text(size: 6pt)[\/#end]])))
  }),
)

#let Sakura-title_slide(color: _sk-rose, tcolor: white, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 14pt,
    box(width: 70%, height: 16pt, layout(s => _sk-branch-rule(s.width, seed: 4))),
    text(fill: _sk-ink, t),
    stack(dir: ltr, spacing: 10pt, _sakura(r: 4pt), _sakura(r: 5pt, color: _sk-pink-d), _sakura(r: 4pt)),
  ),
  top: 0em,
)

// 背景：舞う花びら
#let _sk-background = block(width: 100%, height: 100%, align(top + left, layout(size => {
  let (W, H) = (size.width, size.height)
  let r = _rand(4 * 40, seed: 33)
  for i in range(40) {
    let s = 4pt + r.at(4 * i + 2) * 5pt
    place(dx: r.at(4 * i) * W, dy: r.at(4 * i + 1) * H, rotate(r.at(4 * i + 3) * 180deg, ellipse(width: s, height: s * 1.5, fill: _sk-pink.transparentize(35% + r.at(4 * i + 2) * 30%))))
  }
})))

// 進捗：下端に並んだつぼみが，左から順に咲いていく
#let _sk-progress(r, accent) = layout(size => {
  let n = 12
  let x0 = 40pt
  let gap = (size.width - 2 * x0) / (n - 1)
  let y = size.height - 18pt
  place(dx: x0 - 10pt, dy: y + 8pt, line(length: size.width - 2 * x0 + 20pt, stroke: (paint: _sk-branch.transparentize(30%), thickness: 1.2pt, cap: "round")))
  for i in range(n) {
    let x = x0 + i * gap
    if i / (n - 1) <= r + 1e-9 {
      place(dx: x - 10pt, dy: y - 4pt, _sakura(r: 5pt))
    } else {
      place(dx: x - 4pt, dy: y - 4pt, _sk-bud())
    }
  }
})

#let Sakura-page-setter(footer: none, body) = {
  set page(
    fill: gradient.linear(rgb("fff8fa"), rgb("fde6ee"), angle: 90deg),
    background: _sk-background,
    footer: text(10pt, fill: _sk-rose, footer),
  )
  set text(fill: _sk-ink)
  body
}

// 板：淡い桜色の角丸の板，左上と右下に桜
#let _sk-popup(body, title: none, icon: none, width: auto, accent: _sk-rose, fill: auto, stroke: auto) = {
  let card = block(width: width, spacing: 0pt, radius: 14pt, inset: (x: 20pt, y: 14pt),
    fill: if fill == auto { white.transparentize(5%) } else { fill },
    stroke: if stroke == auto { 1.2pt + _sk-pink } else { stroke },
    _pp-text(body, title, icon, ink: _sk-ink, head: _sk-rose, rule: (paint: _sk-pink, thickness: 1pt, dash: "dotted")))
  let deco = s => {
    place(dx: -12pt, dy: -12pt, _sakura(r: 6pt, color: _sk-pink-d, center: _sk-pink.lighten(60%)))
    place(dx: 8pt, dy: -6pt, _sakura(r: 3.5pt))
    place(dx: s.width - 14pt, dy: s.height - 16pt, _sakura(r: 5pt))
    place(dx: s.width - 26pt, dy: s.height - 4pt, rotate(30deg, ellipse(width: 5pt, height: 7pt, fill: _sk-pink)))
  }
  _with-shadow(card, dx: 2pt, dy: 4pt, radius: 14pt, fill: _sk-rose.transparentize(85%), over: deco)
}

#let _sk-caution(content, icon: auto, width: auto, accent: _sk-rose, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, white.transparentize(10%)), stroke: _or(stroke, 1pt + _sk-pink), radius: 12pt, inset: (x: 10pt, y: 5pt),
  _ct(content, _ct-mark(icon, box(baseline: 30%, _sakura(r: 2.8pt, color: _sk-pink-d))), ink: _sk-ink, gap: .2em))

#let Sakura = (
  caution_theme: _sk-caution,
  popup_theme: _sk-popup,
  slide_theme: Sakura-header_slide,
  title_theme: Sakura-title_slide,
  page_theme: Sakura-page-setter,
  default-color: rgb("c94a78"),
  emph-color: white,
  box-fill: white.transparentize(30%),
  progress_theme: _sk-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _sk-pink,
    stroke: 1pt + _sk-pink-d,
    radius: 20pt,
    inset: (x: .7em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: _sk-rose, body),
  ),
)

// ---- Washi（和紙と墨：繊維の入った紙，筆の線，円相，朱の判子） ------------

#let _wa-paper = rgb("f7f3ea")
#let _wa-ink = rgb("1c1c1c")
#let _wa-red = rgb("c0392b")

// 縦に積んだ漢数字（落款のような縦長の枠）
#let _wa-vertical(n) = {
  let chars = _kanji(n).clusters()
  box(
    stroke: 1.2pt + _wa-red,
    inset: (x: 4pt, y: 3pt),
    stack(dir: ttb, spacing: 1pt, ..chars.map(c => text(size: 10pt, weight: 700, fill: _wa-red, c))),
  )
}

// 円相（筆で描いた丸．少し途切れて，太さに抑揚）
#let _enso(rad, color: _wa-ink) = box(width: 2 * rad + 20pt, height: 2 * rad + 20pt, {
  let n = 60
  let r = _rand(2 * n + 2, seed: 19)
  let a0 = 110deg
  let span = 330deg
  let c = rad + 10pt
  let thick(i) = { let x = i / n; 12pt * (.35 + .65 * calc.sin(x * 180deg)) + 4pt }
  let outer = range(n + 1).map(i => { let a = a0 + span * i / n; let rr = rad + thick(i) / 2 + (r.at(i) - .5) * 1.2pt; (c + rr * calc.cos(a), c + rr * calc.sin(a)) })
  let inner = range(n + 1).rev().map(i => { let a = a0 + span * i / n; let rr = rad - thick(i) / 2 + (r.at(n + 1 + i) - .5) * 1.2pt; (c + rr * calc.cos(a), c + rr * calc.sin(a)) })
  place(polygon(fill: color, stroke: none, ..outer, ..inner))
})

#let Washi-header_slide(title, now: 0, end: 0, color: _wa-ink, tcolor: _wa-paper, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _wa-ink.lighten(30%),
  current-headings: current-headings,
  // 節の始まりの印：朱印風の角印
  mark: _ => {
    box(baseline: -.04em, rect(width: .6em, height: .6em, radius: .05em, fill: _wa-red, inset: 0pt,
      align(center + horizon, rect(width: .44em, height: .44em, stroke: .03em + _wa-paper.transparentize(20%)))))
    h(.3em)
  },
  title-fmt: t => text(size: 1.15em, fill: _wa-ink, t),
  number-fmt: (now, end) => box(baseline: 60%, _wa-vertical(now)),
  rule: () => layout(s => place(dx: 10pt, dy: -2pt, _brush(s.width + 2 * _bleed - 20pt, t: 5pt, seed: 37, color: _wa-ink))),
)

#let Washi-title_slide(color: _wa-ink, tcolor: _wa-paper, ..args) = _title-slide(
  .._title-args(args),
  // 薄墨の円相の上にタイトル
  title-fmt: t => box(width: 100%, height: 150pt, {
    place(center + horizon, _enso(68pt, color: _wa-ink.transparentize(82%)))
    place(center + horizon, text(fill: _wa-ink, t))
    place(center + horizon, dx: 150pt, dy: 30pt, _seal(text(1.4em)[印], size: .45em, rot: 3deg))
  }),
  top: 0em,
)

// 背景：和紙の繊維
#let _wa-background = block(width: 100%, height: 100%, align(top + left, layout(size => {
  let (W, H) = (size.width, size.height)
  let r = _rand(5 * 90, seed: 55)
  for i in range(90) {
    let (x, y) = (r.at(5 * i) * W, r.at(5 * i + 1) * H)
    let len = 6pt + r.at(5 * i + 2) * 18pt
    let a = r.at(5 * i + 3) * 180deg
    let bend = (r.at(5 * i + 4) - .5) * 10pt
    place(curve(
      stroke: (paint: rgb("b9ad94").transparentize(75%), thickness: .4pt, cap: "round"),
      curve.move((x, y)),
      curve.quad((x + len / 2 * calc.cos(a) + bend, y + len / 2 * calc.sin(a) - bend), (x + len * calc.cos(a), y + len * calc.sin(a))),
    ))
  }
})))

// 進捗：下端に朱の判子が一つずつ押されていく
#let _wa-progress(r, accent) = layout(size => {
  let n = 12
  let s = 11pt
  let gap = 22pt
  let x0 = (size.width - (n - 1) * gap - s) / 2
  let y = size.height - s - 7pt
  let rr = _rand(n, seed: 8)
  for i in range(n) {
    let x = x0 + i * gap
    if (i + 1) / n <= r + 1e-9 {
      place(dx: x, dy: y, rotate((rr.at(i) - .5) * 14deg, box(
        width: s, height: s, fill: _wa-red.transparentize(8%), radius: 1.5pt,
        align(center + horizon, box(width: s - 3pt, height: s - 3pt, stroke: .6pt + _wa-paper)),
      )))
    } else {
      place(dx: x, dy: y, box(width: s, height: s, radius: 1.5pt, stroke: (paint: _wa-red.transparentize(65%), thickness: .6pt, dash: "dotted")))
    }
  }
})

#let Washi-page-setter(footer: none, body) = {
  set page(
    fill: gradient.radial(_wa-paper.lighten(30%), _wa-paper, rgb("eee6d4"), radius: 100%),
    background: _wa-background,
    footer: text(10pt, fill: _wa-ink.lighten(30%), footer),
  )
  set text(fill: _wa-ink)
  body
}

// 板：和紙に二重の墨罫，右下に朱印（icon を渡すと朱印の中身になる．既定は「補」）
#let _wa-popup(body, title: none, icon: none, width: auto, accent: _wa-red, fill: auto, stroke: auto) = {
  let paper = if fill == auto { _wa-paper.lighten(55%) } else { fill }
  let ink = _wa-ink
  let card = block(
    width: width, fill: paper,
    stroke: if stroke == auto { 1.3pt + ink } else { stroke },
    spacing: 0pt, inset: (x: 20pt, top: 15pt, bottom: 17pt),
    {
      set align(left)
      set par(first-line-indent: 0em)
      set text(fill: ink)
      if title != none {
        block(spacing: .6em, {
          box(baseline: -.04em, rect(width: .5em, height: .5em, fill: _wa-red))
          h(.4em)
          text(weight: 700, title)
        })
        block(spacing: .7em, line(length: 100%, stroke: .5pt + ink.transparentize(55%)))
      }
      body
    },
  )
  let deco = s => {
    // 内側の細い罫
    place(dx: 4pt, dy: 4pt, rect(width: s.width - 8pt, height: s.height - 8pt, stroke: .4pt + ink.transparentize(25%)))
    // 右下の朱印
    place(dx: s.width - 22pt, dy: s.height - 20pt, rotate(-8deg,
      box(width: 26pt, height: 26pt, fill: _wa-red.transparentize(8%), radius: 2pt,
        align(center + horizon, box(width: 21pt, height: 21pt, stroke: .6pt + _wa-paper,
          align(center + horizon, text(size: 11pt, weight: 700, fill: _wa-paper, if icon != none { icon } else { "補" })))))))
  }
  _with-shadow(card, dx: 2pt, dy: 3pt, radius: 0pt, fill: black.transparentize(82%), over: deco)
}

// 隅の注意書き：細い墨枠の短冊に，朱の小さな落款（icon を渡すと落款の中身になる．既定は「注」）
#let _wa-caution(content, icon: auto, width: auto, accent: _wa-red, fill: auto, stroke: auto) = {
  let seal-body = if icon == auto { "注" } else { icon }
  box(width: width,
    fill: if fill == auto { _wa-paper.lighten(55%) } else { fill },
    stroke: if stroke == auto { (y: .8pt + _wa-ink, x: .4pt + _wa-ink.transparentize(40%)) } else { stroke },
    inset: (left: if icon == none { 10pt } else { 6pt }, right: 12pt, y: 6pt), {
      set align(left)
      set text(size: .8em, fill: _wa-ink)
      if icon != none {
        box(baseline: 20%, rotate(-6deg, reflow: true, box(fill: _wa-red.transparentize(5%), radius: 1.5pt, inset: 2.5pt,
          box(stroke: .5pt + _wa-paper, inset: (x: 2pt, y: 1pt), text(size: .85em, weight: 700, fill: _wa-paper, seal-body)))))
        h(.5em)
      }
      content
    })
}

#let Washi = (
  caution_theme: _wa-caution,
  popup_theme: _wa-popup,
  slide_theme: Washi-header_slide,
  title_theme: Washi-title_slide,
  page_theme: Washi-page-setter,
  default-color: _wa-ink.lighten(10%),
  emph-color: _wa-paper,
  accent-color: _wa-red,
  progress_theme: _wa-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _wa-paper.lighten(40%),
    stroke: (left: 3pt + _wa-red, rest: .8pt + _wa-ink),
    inset: (x: .6em, y: .3em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: _wa-ink, body),
  ),
)

// ---- Terracotta（温かみのある落ち着いた紙面：アイボリー，テラコッタ，セリフ体） ----

#let _tc-ivory = rgb("faf9f5")
#let _tc-ink = rgb("3d3929")
#let _tc-terra = rgb("c96442")
#let _tc-sand = rgb("e8e0d2")
#let _tc-serif = ("Libertinus Serif", "M PLUS 2", ..cjk-fallback)

#let Terracotta-header_slide(title, now: 0, end: 0, color: _tc-terra, tcolor: white, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _tc-ink.lighten(30%),
  current-headings: current-headings,
  top: 12pt,
  title-fmt: t => text(font: _tc-serif, size: 1.2em, weight: 600, fill: _tc-ink, t),
  number-fmt: (now, end) => box(fill: _tc-sand, radius: 20pt, inset: (x: 9pt, y: 4pt), text(size: .55em, fill: _tc-terra, weight: 700)[#now / #end]),
  // 細い砂色の線に，左端だけテラコッタ
  rule: () => layout(s => {
    place(dx: _bleed, line(length: s.width, stroke: .8pt + _tc-sand.darken(8%)))
    place(dx: _bleed, dy: -.7pt, line(length: 46pt, stroke: 2.2pt + _tc-terra))
  }),
)

#let Terracotta-title_slide(color: _tc-terra, tcolor: white, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 14pt,
    text(font: _tc-serif, weight: 600, fill: _tc-ink, t),
    line(length: 60pt, stroke: 2.5pt + _tc-terra),
  ),
  top: 1em,
)

// 進捗：文章を書き進めるように，線の先にカーソル
#let _tc-progress(r, accent) = layout(size => {
  let x0 = 20pt
  let L = size.width - 40pt
  let y = size.height - 12pt
  place(dx: x0, dy: y, line(length: L, stroke: .6pt + _tc-sand.darken(5%)))
  place(dx: x0, dy: y - .5pt, line(length: L * r, stroke: 1.6pt + _tc-terra))
  place(dx: x0 + L * r + 2pt, dy: y - 9pt, rect(width: 2.5pt, height: 11pt, fill: _tc-terra))
})

#let Terracotta-page-setter(footer: none, body) = {
  set page(fill: _tc-ivory, footer: text(10pt, fill: _tc-ink.lighten(30%), footer))
  set text(fill: _tc-ink)
  body
}

// 板：砂色の紙に，上端のテラコッタの太線
#let _tc-popup(body, title: none, icon: none, width: auto, accent: _tc-terra, fill: auto, stroke: auto) = {
  let card = block(width: width, spacing: 0pt, radius: 3pt, inset: (x: 18pt, top: 16pt, bottom: 14pt),
    fill: if fill == auto { _tc-ivory.darken(2%) } else { fill },
    stroke: if stroke == auto { (top: 4pt + _tc-terra, rest: .8pt + _tc-sand.darken(15%)) } else { stroke },
    _pp-text(body, title, icon, ink: _tc-ink, head: _tc-terra))
  _with-shadow(card, dx: 2pt, dy: 4pt, radius: 3pt, fill: _tc-ink.transparentize(85%))
}

#let _tc-caution(content, icon: auto, width: auto, accent: _tc-terra, fill: auto, stroke: auto) = box(width: width,
  fill: _or(fill, _tc-sand), stroke: _or(stroke, none), radius: 20pt, inset: (x: 11pt, y: 5pt),
  _ct(content, _ct-mark(icon, text(font: _tc-serif, weight: 700, fill: _tc-terra)[Note]), ink: _tc-ink, gap: .5em))

#let Terracotta = (
  caution_theme: _tc-caution,
  popup_theme: _tc-popup,
  slide_theme: Terracotta-header_slide,
  title_theme: Terracotta-title_slide,
  page_theme: Terracotta-page-setter,
  default-color: _tc-terra,
  emph-color: white,
  box-fill: white,
  progress_theme: _tc-progress,
  button_theme: (body, color, tcolor) => box(
    fill: _tc-terra,
    radius: 20pt,
    inset: (x: .8em, y: .35em),
    baseline: .3em,
    text(size: .8em, weight: 700, fill: white, body),
  ),
)

// ---- Protest（抗議：プラカード，投票用紙，広がる群衆） ------------------
//   配色は段ボール・黒のマーカー・白い紙だけにして，特定の政党や運動を連想させないようにする

#let _pr-paper = rgb("f6f3ec")
#let _pr-card = rgb("c9a878")
#let _pr-card-d = rgb("8a6a3d")
#let _pr-ink = rgb("1d1d1d")

// プラカード（段ボールの板に黒の太字．少し傾けて，下に棒）
#let _placard(body, rot: -1.5deg, stick: true, inset: (x: 12pt, y: 5pt)) = box(rotate(rot, reflow: true, box({
  let card = box(
    fill: gradient.linear(_pr-card.lighten(8%), _pr-card, _pr-card.darken(6%), angle: 80deg),
    stroke: 1.2pt + _pr-card-d,
    radius: 2pt,
    inset: inset,
    text(fill: _pr-ink, weight: 700, body),
  )
  card
  if stick { place(bottom + center, dy: 9pt, rect(width: 4pt, height: 9pt, fill: rgb("9c7a4c"))) }
})))

// 投票用紙（チェック欄に印）
#let _ballot(now, end) = box(
  fill: white,
  stroke: 1pt + _pr-ink,
  inset: (x: 7pt, y: 4pt),
  {
    box(width: 9pt, height: 9pt, stroke: 1pt + _pr-ink, baseline: 10%, place(curve(
      stroke: (paint: _pr-ink, thickness: 1.4pt, cap: "round", join: "round"),
      curve.move((1.5pt, 4.5pt)),
      curve.line((4pt, 7.5pt)),
      curve.line((10pt, -1pt)),
    )))
    h(5pt)
    text(size: .55em, weight: 700, fill: _pr-ink)[#now / #end]
  },
)

// 人の姿（高さ h．sign: true ならプラカードを掲げる）
#let _person(h, skin, cloth, sign: false) = box(width: h * .5, height: h, {
  let w = h * .5
  if sign {
    place(dx: w * .78, dy: -h * .32, line(end: (0pt, h * .62), stroke: 1pt + rgb("9c7a4c")))
    place(dx: w * .78 - h * .2, dy: -h * .5, rect(width: h * .4, height: h * .22, fill: _pr-card, stroke: .6pt + _pr-card-d))
  }
  place(dx: w / 2 - h * .15, dy: 0pt, circle(radius: h * .15, fill: skin))
  place(dx: w / 2 - h * .21, dy: h * .32, rect(width: h * .42, height: h * .68, radius: (top: h * .18), fill: cloth))
})

#let _pr-skins = (rgb("f1d3b3"), rgb("d9a77c"), rgb("a8714a"), rgb("6b4423"), rgb("e6be96"))
#let _pr-cloth = (rgb("5b6b7a"), rgb("7a5c4a"), rgb("4f6b5a"), rgb("8a7a6a"), rgb("3f4a5a"), rgb("9a8f80"), rgb("6a5f7a"))

// 群衆：n 人を左から並べる（前後 2 列，後ろの列は小さく淡く）
#let _crowd(n, width, h: 24pt, seed: 7) = {
  let r = _rand(4 * n + 4, seed: seed)
  let step = width / calc.max(1, calc.ceil(n / 2) + 1)
  // 後ろの列を先に描く
  for back in (true, false) {
    for i in range(n) {
      if calc.even(i) != back { continue }
      let k = int(i / 2)
      let s = if back { .82 } else { 1.0 } * (.9 + r.at(4 * i) * .2)
      let x = k * step + (if back { step / 2 } else { 0pt }) + (r.at(4 * i + 1) - .5) * step * .3
      let y = if back { -5pt } else { 0pt }
      let person = _person(h * s, _pr-skins.at(int(r.at(4 * i + 2) * 5)), _pr-cloth.at(int(r.at(4 * i + 3) * 7)), sign: calc.rem(i, 3) == 0)
      place(dx: x, dy: y + h - h * s, if back { box(person) } else { person })
    }
  }
}

#let Protest-header_slide(title, now: 0, end: 0, color: _pr-card-d, tcolor: white, current-headings: 0, outline: false) = _header(
  title,
  now: now,
  end: end,
  outline: outline,
  outline-color: _pr-ink.lighten(25%),
  current-headings: current-headings,
  title-fmt: t => if t in (none, []) { hide[あ] } else { _placard(text(size: 1.05em, t), stick: false) },
  number-fmt: _ballot,
  rule: () => layout(s => place(_chalk-line(width: s.width + 2 * _bleed, seed: 91, color: _pr-ink, thickness: 3pt, amp: .8pt, step: 30pt))),
)

#let Protest-title_slide(color: _pr-card-d, tcolor: white, ..args) = _title-slide(
  .._title-args(args),
  title-fmt: t => stack(
    spacing: 14pt,
    _placard(t, rot: -2deg, inset: (x: 26pt, y: 12pt)),
    v(4pt),
  ),
  top: 0em,
)

// 区切りスライド：うっすらと需要曲線（独占モデル）を背景に，プラカードの題名と節の一覧
#let _pr-section(it, color) = context {
  let cur = counter(heading).get().first()
  let a = _appendix-loc()
  let part = if a != none and slide-counter.get().first() >= slide-counter.at(a).first() { "appendix" } else { "main" }
  let hs = _sections(part: part)
  block(width: 100%, height: 100%, {
    // 需要曲線と限界収入（右下がり），価格と数量の軸
    let g = _pr-ink.transparentize(90%)
    place(dx: 8%, dy: 8%, line(end: (0pt, 75%), stroke: 1.2pt + g))
    place(dx: 8%, dy: 83%, line(length: 80%, stroke: 1.2pt + g))
    place(dx: 8%, dy: 10%, line(start: (0pt, 0pt), end: (70%, 70%), stroke: (paint: _pr-card-d.transparentize(80%), thickness: 2pt)))
    place(dx: 8%, dy: 10%, line(start: (0pt, 0pt), end: (35%, 70%), stroke: (paint: _pr-card-d.transparentize(80%), thickness: 1.5pt, dash: "dashed")))
    align(center + horizon, {
      set par(first-line-indent: 0em, leading: .4em)
      _placard(text(1.4em)[#if it.numbering != none { counter(heading).display(it.numbering) } #it.body], rot: -2deg, inset: (x: 22pt, y: 10pt))
      v(1.2em)
      set text(.6em)
      grid(
        columns: if hs.len() > 6 { 2 } else { 1 },
        column-gutter: 3em,
        row-gutter: .55em,
        align: left,
        ..hs.enumerate().map(((i, h)) => if i + 1 == cur { text(weight: 700, fill: _pr-ink, h.body) } else { text(fill: _pr-ink.transparentize(55%), h.body) }),
      )
    })
  })
}

// 進捗：下端の群衆が一人ずつ増えていき，最後のスライドで画面いっぱいになる
#let _pr-progress(r, accent) = layout(size => {
  let N = 64
  let n = int(calc.round(N * r))
  let width = size.width - 40pt
  place(dx: 20pt, dy: size.height - 31pt, box(width: width, height: 29pt, _crowd(n, width * n / N + 1pt, h: 28pt, seed: 7)))
})

#let Protest-page-setter(footer: none, body) = {
  set page(fill: _pr-paper, footer: text(10pt, fill: _pr-ink.lighten(30%), footer))
  set text(fill: _pr-ink)
  body
}


// 板：段ボールに白いビラをテープで留めたもの．見出しは黒マーカー
#let _pr-popup(body, title: none, icon: none, width: auto, accent: _pr-card-d, fill: auto, stroke: auto) = {
  let card = block(width: width, spacing: 0pt, inset: (x: 18pt, top: 18pt, bottom: 14pt),
    fill: if fill == auto { white } else { fill },
    stroke: if stroke == auto { .6pt + _pr-ink.transparentize(80%) } else { stroke },
    _pp-text(body, title, icon, ink: _pr-ink,
      head-fmt: t => box(stroke: (bottom: 3pt + _pr-ink), outset: (bottom: 2pt), text(size: 1.1em, weight: 700, fill: _pr-ink, t))))
  // 下に敷く段ボール（少しはみ出す）と，上の 2 か所のテープ
  let board = s => place(dx: -7pt, dy: -7pt, rotate(1.2deg, rect(width: s.width + 14pt, height: s.height + 14pt, radius: 2pt,
    fill: gradient.linear(_pr-card.lighten(8%), _pr-card, _pr-card.darken(6%), angle: 80deg), stroke: 1.2pt + _pr-card-d)))
  let tape = s => {
    for (x, a) in ((-6pt, -35deg), (s.width - 30pt, 35deg)) {
      place(dx: x, dy: -4pt, rotate(a, rect(width: 36pt, height: 12pt, fill: rgb("e8e2d0").transparentize(20%), stroke: .4pt + black.transparentize(85%))))
    }
  }
  rotate(-1deg, reflow: true, _with-shadow(card, dx: 0pt, dy: 0pt, radius: 0pt, fill: none, under: board, over: tape))
}

// 小さな手書きのプラカード
#let _pr-caution(content, icon: auto, width: auto, accent: _pr-card-d, fill: auto, stroke: auto) = box(rotate(1.5deg, reflow: true, box(width: width,
  fill: _or(fill, gradient.linear(_pr-card.lighten(8%), _pr-card, angle: 80deg)), stroke: _or(stroke, 1pt + _pr-card-d), radius: 2pt, inset: (x: 9pt, y: 5pt),
  _ct(text(weight: 700, content), _ct-mark(icon, text(weight: 900)[!]), ink: _pr-ink))))

#let Protest = (
  caution_theme: _pr-caution,
  popup_theme: _pr-popup,
  slide_theme: Protest-header_slide,
  title_theme: Protest-title_slide,
  page_theme: Protest-page-setter,
  default-color: _pr-card-d,
  emph-color: white,
  box-fill: white,
  accent-color: _pr-card-d,
  section_theme: _pr-section,
  progress_theme: _pr-progress,
  button_theme: (body, color, tcolor) => _placard(text(size: .8em, body), rot: 0deg, stick: false, inset: (x: .6em, y: .3em)),
)
