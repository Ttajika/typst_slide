// =============================================================
//  dynamic.typ : スライド本体と動的スライド（only / onlya / pause / conly）
// =============================================================
//
//  仕組み
//  - #slide は本体を「必要な枚数」だけ繰り返し出力する．
//    1 枚目が 0 番，2 枚目が 1 番，… （only(1) は 2 枚目に出る）
//  - only / onlya / pause は「このスライドには何番まで必要か」を
//    _need に登録し，#slide は _need.final() から枚数を決める．
//  - 状態の更新はすべて関数形式（d => ...）で行うので，
//    文書が 2〜3 回のレイアウトで収束する．

#import "config.typ": cetz, fade-amount
#import "theorem.typ": _thm-begin, _thm-restore, _thm-end, _faded

#let slide-counter = counter("zemi-slide")      // 右上のスライド番号
#let _slide-id = counter("zemi-slide-id")       // #slide ごとの通し番号
#let _sub = state("zemi-sub", 0)                // 今描いているのは何枚目か（0 始まり）
#let _need = state("zemi-sub-need", (:))        // slide-id -> 必要な最大番号
#let _pause = counter("zemi-pause")             // スライド内の pause の通し番号
#let _handout = state("zemi-handout", false)    // ハンドアウトモード（-1 番 = 全部表示）

// このスライドに n 番目のサブスライドが必要だと登録する（context 内で呼ぶ）
#let _register(n) = {
  let id = str(_slide-id.get().first())
  _need.update(d => {
    d.insert(id, calc.max(d.at(id, default: 0), n))
    d
  })
}

// 非表示のときの描き方
//   mode: none -> 何も描かない（レイアウトも詰める）
//   mode: "h"  -> 見えないが場所は確保する
//   mode: "t"  -> 薄く描く
#let showstyles(mode: none, body) = {
  if mode == "t" {
    _faded.update(true)
    context {
      let f = text.fill
      set text(fill: f.transparentize(fade-amount)) if type(f) == color
      body
    }
    _faded.update(false)
  } else if mode == "h" {
    hide(body)
  }
}

// number 番目（整数または配列）のときだけ表示
#let only(number, body, mode: none) = context {
  let ns = if type(number) == int { (number,) } else { number }
  _register(calc.max(..ns))
  let s = _sub.get()
  if s == -1 or s in ns { body } else { showstyles(mode: mode, body) }
}

// number 番目以降に表示
#let onlya(number, body, mode: none) = context {
  _register(number)
  let s = _sub.get()
  if s == -1 or s >= number { body } else { showstyles(mode: mode, body) }
}

// 書いた順に 1 枚ずつ表示
#let pause(body, slabel: "", mode: none) = {
  _pause.step()
  context {
    let i = _pause.get().first()
    _register(i)
    let s = _sub.get()
    if slabel != "" and s <= 0 [#metadata(none)#label(slabel)]
    if s == -1 or s >= i { body } else { showstyles(mode: mode, body) }
  }
}

// CeTZ のキャンバス内で使う only．context の中で呼ぶこと．
//   #context cetz.canvas({ conly(1, circle((0,0))) })
#let conly(number, body, mode: none, bounds: true) = {
  let ns = if type(number) == int { (number,) } else { number }
  cetz.draw.content((0, 0), context _register(calc.max(..ns)))
  let s = _sub.get()
  if s == -1 or s in ns { body } else { cetz.draw.hide(body, bounds: bounds) }
}

// 見出しカウンタを level の位置で 1 つ戻す（サブスライドで番号を進めないため）
#let _rewind-heading(level) = counter(heading).update((..n) => {
  let a = n.pos()
  if a.len() >= level { a.at(level - 1) -= 1 }
  a
})

// スライド本体
//   title    : タイトル
//   slabel   : ラベル（文字列）．#showslidenumber(label: <...>) で参照できる
//   level    : 見出しレベル（1 ならヘッダーのアウトラインに載る）
//   subslides: 枚数を手動で増やしたいとき（通常は自動）
//   outlined : false にすると目次・ヘッダーのアウトラインに載せない
#let slide(title: "", body, slabel: "", level: 1, subslides: 0, outlined: true, ..args) = {
  _slide-id.step()
  _thm-begin
  context {
    let id = str(_slide-id.get().first())
    let n = calc.max(subslides, _need.final().at(id, default: 0))
    // ハンドアウトでは 1 枚だけ，全部表示した状態（-1 番）で出す
    let pages = if _handout.get() { (-1,) } else { range(n + 1) }
    for k in pages {
      _sub.update(k)
      _pause.update(0)
      _thm-restore
      if k <= 0 {
        let h = heading(level: level, outlined: outlined, title)
        if slabel == "" { h } else [#h#label(slabel)]
      } else {
        slide-counter.update(x => x - 1)
        _rewind-heading(level)
        heading(level: level, outlined: false, title)
      }
      body
    }
    _sub.update(0)
  }
  _thm-end
}
