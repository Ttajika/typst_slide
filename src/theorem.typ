// =============================================================
//  theorem.typ : 定理環境・箱
// =============================================================
//
//  番号は種類（kind）ごとに数える．動的スライドで同じ定理が何枚出ても
//  番号は 1 回分しか進まない（#slide の各サブスライドの冒頭で番号を巻き戻す）．
//  label は参照（@lab）したいときだけ付ければよい．

#import "config.typ": default-color

#let _faded = state("zemi-faded", false)   // mode:"t" で薄く描いている最中か
#let _thm = state("zemi-thm", (cur: (:), base: (:), hi: (:)))
#let _placed = state("zemi-thm-labels", ())

// #slide から呼ばれる番号の管理
#let _thm-begin = _thm.update(d => (cur: d.cur, base: d.cur, hi: d.cur))
#let _thm-restore = _thm.update(d => (..d, cur: d.base))
#let _thm-end = _thm.update(d => (..d, cur: d.hi, base: d.hi))
#let _thm-step(kind) = _thm.update(d => {
  let c = d.cur.at(kind, default: 0) + 1
  d.cur.insert(kind, c)
  d.hi.insert(kind, calc.max(d.hi.at(kind, default: 0), c))
  d
})

// タイトル付きの枠（上にタイトル帯，下に本文）
#let tbox(title-color, frame-color, title, body, fill: none) = context {
  let faded = _faded.get()
  let fc = if faded { frame-color.transparentize(60%) } else { frame-color }
  let tc = if faded { title-color.transparentize(60%) } else { title-color }
  set par(first-line-indent: 0em)
  set align(left)
  block(width: 100%, stroke: 3pt + fc, radius: 4pt, clip: true, fill: none, above: .8em, below: .8em, {
    if title != none and title != [] {
      block(width: 100%, fill: fc, inset: (x: 10pt, y: 6pt), spacing: 0pt, text(fill: tc, weight: 700, title))
    }
    block(width: 100%, fill: fill, inset: (x: 10pt, y: 8pt), spacing: 0pt, body)
  })
}

// 定理型の共通部分（figure として出力し，テンプレート側の show figure で枠を付ける）
#let theorem-base(title: none, kind: "Theorem", label: none, body) = {
  _thm-step(kind)
  context {
    let num = _thm.get().cur.at(kind)
    let sup = [#kind #num]
    let cap = if title == none [#sup.] else [#sup (#title).]
    let fig = figure(kind: "zemi-thm", supplement: sup, caption: cap, body)
    if label == none { return fig }
    let key = str(label)
    if key in _placed.get() { fig } else {
      [#fig#std.label(key)]
      _placed.update(a => a + (key,))
    }
  }
}

// 旧版との互換用（frame_color は未使用）
#let theorem(title: none, label: none, kind: "Theorem", frame_color: none, body) = theorem-base(
  title: title, kind: kind, label: label, body,
)
#let prop(title: none, label: none, frame_color: none, body) = theorem-base(title: title, kind: "Proposition", label: label, body)
#let lemma(title: none, label: none, frame_color: none, body) = theorem-base(title: title, kind: "Lemma", label: label, body)
#let cor(title: none, label: none, frame_color: none, body) = theorem-base(title: title, kind: "Corollary", label: label, body)
#let claim(title: none, label: none, frame_color: none, body) = theorem-base(title: title, kind: "Claim", label: label, body)
#let definition(title: none, label: none, frame_color: none, body) = theorem-base(title: title, kind: "Definition", label: label, body)
#let assumption(title: none, label: none, frame_color: none, body) = theorem-base(title: title, kind: "Assumption", label: label, body)

#let proof(title: none, body) = {
  let head = if title == none [Proof.] else [Proof of #title.]
  par(first-line-indent: 0em)[#strong(head) #h(1em) #body #h(1fr) $qed$]
}

// 番号なしの箱．色を指定しなければテーマの色を使う
#let bbox(title: none, body, boxcolor: none, title_color: none) = {
  if boxcolor != none or title_color != none {
    tbox(
      if title_color == none { white } else { title_color },
      if boxcolor == none { default-color } else { boxcolor },
      title,
      body,
    )
  } else {
    figure(kind: "zemi-box", supplement: none, numbering: none, caption: title, body)
  }
}
