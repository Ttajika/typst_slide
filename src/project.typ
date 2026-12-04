// =============================================================
//  project.typ : 文書全体の設定（#show: project.with(...)）
// =============================================================

#import "config.typ": *
#import "themes.typ": default-theme
#import "dynamic.typ": slide, slide-counter, _handout
#import "navigation.typ": _sections, _main-end, _appendix-loc, _button-style, _default-button
#import "theorem.typ": tbox

#let _theme-color = state("zemi-theme-color", default-color)

#let project(
  title: "",
  title_notes: none,
  authors: (),
  institutions: (),
  notes: (),
  date: "",
  default_color_p: none,      // テーマの強調色を上書き
  emph_color_p: none,         // テーマの枠タイトル色を上書き
  textcolor: none,            // 本文の色を上書き（none ならテーマのまま）
  strong_color: none,         // （旧版との互換用・未使用）
  size: 18pt,
  body-font: body-font,
  sans-font: sans-font,
  math-font: math-font,
  header-outline: false,      // ヘッダーに節の一覧を出す
  header-number: false,       // 見出しに節番号を出す
  header-numbering_inf: 3,    // このレベル未満の見出しにだけ番号を出す
  theme: default-theme,
  footer: none,
  handout: false,             // true: 動的スライドを 1 枚にまとめる（配布・印刷用）
  progress-bar: false,        // true: 画面下端に進捗バー
  section-slides: false,      // true: 節（= 見出し）ごとに区切りスライドを入れる
  body,
) = {
  let color = if default_color_p == none { theme.at("default-color") } else { default_color_p }
  let tcolor = if emph_color_p == none { theme.at("emph-color") } else { emph_color_p }
  // 区切りスライド・進捗バーの色（テーマに accent-color があればそれ）
  let accent = theme.at("accent-color", default: color)

  set document(
    title: title,
    author: authors.filter(a => type(a) == str),
  )
  set page("presentation-16-9", margin: (right: 15pt, top: 2pt, left: 20pt, bottom: 30pt))
  show: theme.at("page_theme").with(footer: footer)

  // ---- 文字 ----
  set text(font: body-font, lang: "ja", region: "JP", size: size, weight: 400, bottom-edge: "bounds")
  set text(fill: textcolor) if textcolor != none
  show emph: set text(fill: color)
  show strong: set text(font: sans-font, fill: color, weight: 700)
  show math.equation: set text(font: math-font, weight: 400, size: size * 1.05)
  set par(justify: false, first-line-indent: 1em, leading: .5em)

  // ---- 見出し = スライドの区切り ----
  set heading(numbering: "1.1.")
  // 節の区切りスライド（テーマに section_theme があればそれを使う）
  let section-slide = theme.at("section_theme", default: (it, color) => context {
    let cur = counter(heading).get().first()
    // 区切りスライドはまだ番号を進めていないので，ここで付録かどうかを判定する
    let a = _appendix-loc()
    let part = if a != none and slide-counter.get().first() >= slide-counter.at(a).first() { "appendix" } else { "main" }
    let hs = _sections(part: part)
    let fill = text.fill
    let faint = if type(fill) == std.color { fill.transparentize(55%) } else { fill }
    let num(i, h) = if h.numbering != none { numbering(h.numbering, i + 1) }
    set par(first-line-indent: 0em, leading: .4em)
    block(width: 100%, height: 100%, inset: (x: 8%, y: 12%), align(center + horizon, {
      text(1.7em, weight: 700, fill: color)[#if it.numbering != none { counter(heading).display(it.numbering) } #it.body]
      v(-.2em)
      line(length: 50%, stroke: 2pt + color)
      v(.4em)
      set text(.6em)
      grid(
        columns: if hs.len() > 6 { 2 } else { 1 },
        column-gutter: 3em,
        row-gutter: .55em,
        align: left,
        ..hs.enumerate().map(((i, h)) => if i + 1 == cur {
          text(weight: 700, fill: color)[#num(i, h) #h.body]
        } else {
          text(fill: faint)[#num(i, h) #h.body]
        }),
      )
    }))
  })

  show heading: it => {
    pagebreak(weak: true)
    if section-slides and it.level == 1 and it.outlined {
      section-slide(it, accent)
      pagebreak()
    }
    slide-counter.step()
    _heading-info.update((level: it.level, accent: accent))
    context {
      // 番号：本編は「今/本編の総数」，付録は「A1/A3」のように
      let now = slide-counter.get().first()
      let main-end = _main-end()
      let (now, end) = if _appendix-loc() != none and now > main-end {
        ("A" + str(now - main-end), "A" + str(slide-counter.final().first() - main-end))
      } else { (now, main-end) }
      let numbered = (
        header-number and it.numbering != none and it.level < header-numbering_inf and it.body != []
      )
      (theme.at("slide_theme"))(
        if not numbered { it.body } else if it.level == 1 [#counter(heading).display(it.numbering) #it.body] else {
          // レベル 2 以降は番号を小さく薄くして，見出しの本文を主役にする
          let num = counter(heading).display(it.numbering)
          [#context {
            let f = text.fill
            text(size: .8em, fill: if type(f) == std.color { f.transparentize(40%) } else { f }, num)
          } #it.body]
        },
        now: now,
        end: end,
        color: color,
        tcolor: tcolor,
        current-headings: counter(heading).get().first(),
        outline: header-outline,
      )
    }
  }

  // ---- 進捗表示（付録では出さない） ----
  //   テーマに progress_theme: (ratio, accent) => content があればそれで描く（ページ全体が座標系）
  let progress = theme.at("progress_theme", default: (r, accent) => {
    let inset = theme.at("progress-inset", default: (x: 0pt, bottom: 0pt))
    let w = 100% - 2 * inset.x
    place(bottom + left, dx: inset.x, dy: -inset.bottom, rect(width: w, height: 3pt, fill: accent.transparentize(80%)))
    place(bottom + left, dx: inset.x, dy: -inset.bottom, rect(width: w * r, height: 3pt, fill: accent))
  })
  set page(foreground: if progress-bar {
    context {
      let a = _appendix-loc()
      let last = if a == none { counter(page).final().first() } else { a.page() }
      let cur = here().page()
      if cur <= last and cur > 1 {
        let r = (cur - 1) / calc.max(1, last - 1)
        block(width: 100%, height: 100%, align(top + left, progress(r, accent)))
      }
    }
  })
  _handout.update(handout)

  // ---- ボタン（テーマに button_theme: (body, color, tcolor) => content があればそれ） ----
  let btn = theme.at("button_theme", default: _default-button)
  _button-style.update(_ => body => btn(body, color, tcolor))   // 関数を値として保存する
  _popup-style.update(_ => theme.at("popup_theme", default: none))
  _caution-style.update(_ => theme.at("caution_theme", default: none))

  // ---- 箇条書き ----
  // 箇条書きの記号は普通の文字（Font Awesome が無くても崩れない）．
  // テーマの飾りのアイコン（太陽，雪の結晶など）は Font Awesome 6 Free を使う
  fa-version("6")
  set list(marker: (
    text(fill: color, weight: 700, "›"),
    text(fill: color, weight: 700, size: .9em, "»"),
    text(fill: color, size: .8em, "▸"),
  ))
  set enum(numbering: "1.a.")

  // ---- 定理・箱 ----
  _theme-color.update(color)
  let box-fill = theme.at("box-fill", default: none)   // 枠の本文の背景（テーマで指定可）
  show figure.where(kind: "zemi-thm"): it => tbox(tcolor, color, it.caption.body, it.body, fill: box-fill)
  show figure.where(kind: "zemi-box"): it => tbox(
    tcolor,
    color,
    if it.caption != none { it.caption.body },
    it.body,
    fill: box-fill,
  )
  show ref: it => {
    let el = it.element
    if el != none and el.func() == figure and el.kind == "zemi-thm" {
      link(el.location(), el.supplement)
    } else { it }
  }

  // ---- タイトルスライド ----
  set footnote(numbering: "*")
  slide(title: [], level: 2, outlined: false, {
    (theme.at("title_theme"))(
      color: color,
      tcolor: tcolor,
      outline: header-outline,
      title: title,
      title_notes: title_notes,
      date: date,
      authors: authors,
      institutions: institutions,
    )
  })
  counter(heading).update(0)
  counter(footnote).update(0)
  set footnote(numbering: "1")

  body
}

// 右矢印（テーマの色）
#let ya = context text(fill: _theme-color.get(), sym.arrow.r)
