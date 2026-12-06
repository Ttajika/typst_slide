// =============================================================
//  zemi-slides 解説書
//  コンパイル（パッケージのフォルダで）:
//    typst compile --root . --font-path fonts docs/guide.typ docs/guide.pdf
//  テーマ見本 docs/themes/*.pdf は docs/gallery.typ から作る（gallery.typ 冒頭を参照）
//  新機能（popup・caution-box）の見本 docs/themes-extra/*.pdf は docs/gallery-extra.typ から作る
// =============================================================

#let accent = rgb("1f6f8b")
#let soft = rgb("eef5f8")

#set document(title: "zemi-slides 解説書", author: "Tomoya Tajika")
#set page(
  paper: "a4",
  margin: (x: 2cm, top: 2.2cm, bottom: 2.2cm),
  numbering: "1",
  header: context {
    if here().page() > 1 {
      set text(8pt, fill: gray)
      [zemi-slides 解説書 #h(1fr) Typst 0.15.1 対応]
    }
  },
)
#set text(font: ("M PLUS 2",), lang: "ja", region: "JP", size: 10.5pt, weight: 400)
#set par(justify: true, leading: .75em, first-line-indent: 0em, spacing: 1.1em)
#show math.equation: set text(font: "New Computer Modern Math")

#set heading(numbering: "1.1")
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  set text(17pt, weight: 700, fill: accent)
  block(below: .9em, {
    it
    v(-.4em)
    line(length: 100%, stroke: 1.5pt + accent)
  })
}
#show heading.where(level: 2): set text(12.5pt, weight: 700, fill: accent)
#show heading.where(level: 2): set block(above: 1.6em, below: .8em)
#show heading.where(level: 3): set text(11pt, weight: 700)

#show raw: set text(font: ("DejaVu Sans Mono", "M PLUS 2"), size: 9pt)
#show raw.where(block: true): it => block(
  width: 100%,
  fill: soft,
  inset: (x: 10pt, y: 8pt),
  radius: 4pt,
  stroke: (left: 3pt + accent),
  it,
)
#show raw.where(block: false): box.with(fill: soft, inset: (x: 2pt), outset: (y: 2pt), radius: 2pt)

#set table(stroke: (x, y) => (top: if y <= 1 { .8pt } else { .3pt } + gray, bottom: .8pt + gray), inset: (x: 6pt, y: 5pt))
#show table.cell.where(y: 0): set text(weight: 700)
#show table: set par(justify: false)

#let note(body) = block(width: 100%, fill: rgb("fff8e1"), inset: 9pt, radius: 4pt, stroke: (left: 3pt + rgb("f4a261")), body)
#let shot(theme, page) = box(stroke: .5pt + gray.lighten(30%), image("themes/" + theme + ".pdf", page: page, width: 100%))

// ---------------- 表紙 ----------------
#page(numbering: none, header: none, {
  v(3cm)
  align(center, {
    text(30pt, weight: 700, fill: accent)[zemi-slides 解説書]
    v(.2em)
    text(13pt)[Typst で作る学術発表スライドのテンプレート]
    v(.6em)
    text(10pt, fill: gray)[version 0.2.0 ・ Typst 0.15.1 対応]
  })
  v(1.4cm)
  let names = ("default-theme", "BlackBoard", "Simple", "Tropical", "StateTV", "Psychedelic", "Island", "Snowfall", "Frost", "Holiday", "Hatch", "Scroll", "Clay", "Hiiro", "Meiji", "Showa", "Cyber", "Space", "Oshogatsu", "Chocolate", "Notebook", "Sakura", "Washi", "Terracotta", "Protest")
  // 4 枚ずつ並べ，最後の段は中央に寄せる
  let gap = 5pt
  let w = (17cm - 3 * gap) / 4
  for row in names.chunks(4) {
    align(center, grid(columns: (w,) * row.len(), gutter: gap, ..row.map(n => shot(n, 1))))
    v(gap, weak: true)
  }
})

#outline(title: [目次], indent: 1.5em, depth: 2)

// =============================================================
= はじめに

zemi-slides は，経済学などの学術発表を想定したスライドのテンプレートです．見出しを書くだけでスライドが区切られ，定理環境，段階的に表示する動的スライド，目次やスライド番号，25 種類のテーマなどが使えます．

== フォルダの構成

#table(
  columns: (auto, 1fr),
  [ファイル], [内容],
  [`main.typ`], [サンプル．これをコピーして自分のスライドを書く],
  [`lib.typ`], [入口．`#import "lib.typ": *` で全機能を読み込む],
  [`src/config.typ`], [既定のフォント・色，使うパッケージのバージョン],
  [`src/project.typ`], [文書全体の設定（`#show: project.with(...)`）],
  [`src/dynamic.typ`], [`slide`，`only`，`onlya`，`pause`，`conly`],
  [`src/theorem.typ`], [定理環境，証明，箱],
  [`src/navigation.typ`], [目次，スライド番号，ボタン，付録],
  [`src/layout.typ`], [段組み `cols`],
  [`src/themes.typ`], [25 種類のテーマ],
  [`fonts/`], [手元用のフォント置き場（配布物には含めない）],
  [`docs/`], [この解説書と，テーマ見本の元ファイル],
)

== フォントの準備

配布物にはフォントを含めていません．次のフォントを用意してください．

#table(
  columns: (auto, auto, 1fr),
  [フォント], [用途], [入手先],
  [M PLUS 2], [本文・見出し], [Google Fonts\ `fonts.google.com/specimen/M+PLUS+2`],
  [Font Awesome 6 Free], [テーマの飾りのアイコン], [GitHub のリリース（6.x の desktop 版 zip の `otfs` フォルダ）\ `github.com/FortAwesome/Font-Awesome/releases`],
)

パソコンにインストールするか，プロジェクト内の `fonts` フォルダに置きます．Web アプリではプロジェクトにアップロードします．

- M PLUS 2 が無くても文字化けはしません．警告が出たうえで，日本語は手元にある別の日本語フォントで表示されます．好きなフォントを使うなら `body-font:` と `sans-font:` で指定します．
- Font Awesome が必要なのは一部のテーマだけです（Tropical，StateTV，Psychedelic，Island，Snowfall，Frost，Holiday，Scroll の飾りと進捗表示）．default-theme，BlackBoard，Simple，Hatch，Clay，Hiiro，Meiji，Showa，Cyber，Space，Oshogatsu，Chocolate，Notebook，Sakura，Washi，Terracotta，Protest は無くても崩れません．

== コンパイルの仕方

フォントを `fonts` フォルダに置いた場合は，その場所を指定してコンパイルします（インストールした場合は `--font-path` は不要です）．

```sh
typst compile --font-path fonts main.typ     # PDF を作る
typst watch   --font-path fonts main.typ     # 保存するたびに作り直す
```

VS Code の Tinymist を使う場合は，設定の `tinymist.fontPaths` に `fonts` フォルダを追加してください．

#note[
  数式フォントは既定で Typst 内蔵の New Computer Modern Math です．`math-font: "Fira Math"` のように別のフォントを指定する場合は，そのフォントをパソコンに入れておく必要があります．
]

== 最小の例

```typ
#import "lib.typ": *

#show: project.with(
  title: "発表のタイトル",
  authors: ("著者 1", "著者 2"),
  institutions: ("日本大学",),
  theme: BlackBoard,
)

= はじめに

- 見出し 1 つが 1 枚のスライドになります．

= 結果

#theorem[定理の本文．]
```

1 枚目には自動でタイトルスライドが入り，以降は見出し（`=`）ごとに新しいスライドになります．

// =============================================================
= テーマ一覧
<sec-theme-list>

`project.with(theme: ...)` にテーマ名を書くと切り替わります．各テーマの見本は，左上からタイトルスライド，本文，定理，節の区切りスライドです．画面の下端やヘッダーには，そのテーマ独自の進捗表示（`progress-bar: true` のとき）が出ています．

#let theme-entry(name, desc, progress, pages: (1, 3, 5, 4)) = block(breakable: false, below: 1.6em, {
  set par(justify: false)
  heading(level: 2, numbering: none, outlined: false, name)
  v(-.4em)
  text(9.5pt)[#raw("theme: " + name) #h(.6em) #desc]
  linebreak()
  text(9.5pt, fill: gray.darken(30%))[進捗表示：#progress]
  v(.3em)
  grid(
    columns: (1fr, 1fr),
    gutter: 6pt,
    ..pages.map(p => shot(name, p)),
  )
})

#theme-entry("default-theme", [白地に青緑．右上の丸の中にスライド番号（今 / 全体）．], [動画のシークバー風のつまみ])
#theme-entry("BlackBoard", [深緑の黒板．木目のある木の枠，チョークと黒板消しの載った粉受け，揺れのあるチョークの線．], [ヘッダーの節一覧の下を黄チョークで塗っていく])
#theme-entry("Simple", [白地と灰色だけの最小限の装飾．], [細い線の上に節ごとの点．通った節は塗りつぶし])
#theme-entry("Tropical", [赤地に黄色．タイトルは角を丸めた赤い札．], [導火線が燃えていき，最後のスライドで爆弾が爆発])
#theme-entry("StateTV", [国営放送風．濃い赤に金，★と金の二重線．], [馬が下端を駆け抜け，金の帯が伸びる])
#theme-entry("Psychedelic", [暗い紫の地に虹色の見出しと線．ネオンピンクの強調．], [虹色の尾を引いてロケットが飛ぶ])
#theme-entry("Island", [空・海・砂浜のグラデーション．珊瑚色の札と波線．], [下端の波の上を帆船が渡っていく])
#theme-entry("Snowfall", [雪の降る夜空．雪の結晶を並べた線．], [雪が積もっていき，先頭に雪だるま])
#theme-entry("Frost", [氷のような明るい地につらら．定理の枠はすりガラス風．], [氷の上をスケーターが滑る])
#theme-entry("Holiday", [深緑・赤・金のクリスマス風．キャンディ柄の線．], [電飾が端から順に点いていく])
#theme-entry("Hatch", [朝の巣のようなクリーム色と茶色．小枝を編んだような線．スライド番号は卵の中．], [卵にひびが入っていき，最後のスライドでひよこが生まれる（`progress-bar` に関係なく常に表示）．右下は最後のスライド], pages: (1, 3, 5, 7))
#theme-entry("Scroll", [古文書の巻物．古びた紙に左右の巻き軸，筆の線．スライド番号は朱の落款．], [羽根ペンが下端に墨の線を書き進める])
#theme-entry("Clay", [楔形文字の粘土板．石の台に置いた粘土板に，刻んだ見出しと線，楔の模様（実在の文字ではない）．], [下端に楔が一つずつ押されていく])
#theme-entry("Hiiro", [緋色と金．金の房飾りの付いた赤い帯と，垂れ幕のタイトル．`hiiro(logo: image("logo.png"))` でヘッダーとタイトルにロゴを載せられる（ロゴは各組織の使用規程に従って用意する）．], [下端の金の線に房が一本ずつ増えていく])
#theme-entry("Meiji", [明治・大正のレトロモダン．生成りの紙を二重罫の枠で囲み，題名の左に朱の縦線．スライド番号は「第三頁」のように漢数字．タイトルは証書風の飾り枠．], [蒸気機関車が煙を上げて線路を走る])
#theme-entry("Showa", [昭和レトロ．クリーム色に橙・からし・こげ茶の三本線．スライド番号はブラウン管テレビの画面に，タイトルはホーロー看板風．], [右下のカセットテープのテープが左から右のリールへ巻き取られていく])
#theme-entry("Cyber", [近未来．濃紺に方眼のグリッドとネオンの線．題名は照準のようなカギ括弧で囲み，スライド番号は「05/14」の計器表示．], [下端のネオンのバーと「LOADING 36%」の表示．最後は「COMPLETE」])
#theme-entry("Space", [宇宙．星と星雲の夜空に軌道の弧．スライド番号は輪のある惑星の上．], [ロケットが地球から月へ飛び，最後のスライドで月に着く])
#theme-entry("Oshogatsu", [お正月．生成りの地に金箔を散らし，紅・金・紅の水引の線．タイトルは扇と梅で飾る．], [凧が少しずつ高く揚がっていく])
#theme-entry("Chocolate", [チョコレート．ミルクチョコ色の地に，とろりと垂れるチョコの線．タイトルは板チョコのパネル．], [下端の板チョコが一片ずつ食べられ，最後は銀紙だけ])
#theme-entry("Notebook", [大学ノート．罫線と赤い余白線，左端にリングの穴．スライド番号はノートの「No.」欄，タイトルは表紙のラベル．], [鉛筆が下端に線を引き進める])
#theme-entry("Sakura", [桜．淡い桜色の地に花びらが舞い，見出しの下は花の付いた枝．スライド番号は桜の花の真ん中．], [下端に並んだつぼみが，左から順に咲いていく])
#theme-entry("Washi", [和紙と墨．繊維の入った紙に筆の線．スライド番号は縦に並べた漢数字，タイトルは薄墨の円相と朱の判子．], [下端に朱の判子が一つずつ押されていく])
#theme-entry("Terracotta", [温かみのある落ち着いた紙面．アイボリーの地にテラコッタの差し色，見出しはセリフ体．余白を広くとった静かなデザイン．], [文章を書き進めるように，線の先にカーソルが付いて伸びていく])
#theme-entry("Protest", [抗議．段ボールのプラカードに題名，スライド番号は投票用紙のチェック欄．区切りスライドの背景に独占モデルの需要曲線と限界収入．配色は段ボール・黒・白だけで，特定の政党や運動を連想させない．], [下端の群衆が一人ずつ増えていき，最後のスライドで画面いっぱいになる])

// =============================================================
= 基本の使い方

== `project` の引数

`#show: project.with(...)` で文書全体を設定します．

#table(
  columns: (auto, auto, 1fr),
  [引数], [既定値], [内容],
  [`title`], [`""`], [タイトル],
  [`title_notes`], [`none`], [タイトルに付ける脚注],
  [`authors`], [`()`], [著者名の配列（3 人ごとに折り返し）],
  [`institutions`], [`()`], [所属の配列],
  [`date`], [`""`], [日付],
  [`theme`], [`default-theme`], [テーマ（@sec-theme-list の 25 種類，または自作）],
  [`size`], [`18pt`], [本文の文字サイズ],
  [`header-outline`], [`false`], [ヘッダーに節の一覧を出す],
  [`header-number`], [`false`], [見出しに節番号を付ける],
  [`header-numbering_inf`], [`3`], [このレベル未満の見出しにだけ番号を付ける],
  [`footer`], [`none`], [フッターの内容],
  [`body-font`, `sans-font`], [`"M PLUS 2"`], [本文と太字のフォント],
  [`math-font`], [New Computer Modern Math], [数式のフォント],
  [`default_color_p`], [`none`], [テーマの強調色を上書き],
  [`emph_color_p`], [`none`], [枠のタイトル文字の色を上書き],
  [`textcolor`], [`none`], [本文の色を上書き],
  [`progress-bar`], [`false`], [進捗表示を出す（@sec-extra）],
  [`section-slides`], [`false`], [節ごとに区切りスライドを入れる],
  [`handout`], [`false`], [配布用にまとめる],
)

== 見出しとスライド

見出しがスライドの区切りです．

- `= 見出し`：新しいスライド．ヘッダーの節一覧と目次に載ります．
- `== 見出し`：新しいスライド．節一覧と目次には載りません．
- `==`（題名なし）：題名のないスライド．

見出しのレベルは見た目でも区別されます．`=`（節の始まり）のスライドでは，題名の左にテーマの強調色の印（多くのテーマでは ●，Cyber では `#`，Sakura では桜など）が付きます．`==` のスライドには印が付かず，節番号を出しているとき（`header-number: true`）は「1.1.」の部分が小さく薄くなります．

`#slide` を使うと，題名・ラベル・レベルを指定してスライドを作れます．動的スライド（@sec-dynamic）は `#slide` の中で使います．

```typ
#slide(title: [スライドの題名], slabel: "intro", level: 1)[
  本文
]
```

#table(
  columns: (auto, 1fr),
  [引数], [内容],
  [`title`], [題名],
  [`slabel`], [ラベル（文字列）．番号の参照やボタンの飛び先に使う],
  [`level`], [見出しのレベル．1 なら節一覧と目次に載る],
  [`outlined`], [`false` にすると節一覧と目次に載せない],
  [`subslides`], [サブスライドの枚数を手動で増やす（通常は自動）],
)

== 目次・スライド番号・ボタン

```typ
#slide-outline()                     // 目次（節の名前とスライド番号）
#slide-outline(n_columns: 2)         // 2 段組みの目次
#showslidenumber()                   // 今のスライド番号
#showslidenumber(label: <intro>)     // ラベルを付けたスライドの番号
#button(<intro>)[最初へ]             // ラベルのスライドへ飛ぶボタン
```

ボタンの見た目はテーマに合わせて変わります（BlackBoard ならチョークの縁取り，StateTV なら金地に ★ など）．`#button(<intro>, fill: eastern)[...]` のように `fill` や `stroke` を指定すると，好きな色のボタンにできます．

見出しの後ろに `<ラベル>` を書くと，そのスライドにラベルが付きます．

```typ
= はじめに
<intro>
```

== フッター

`footer` に好きな内容を渡せます．たとえば左に著者名，右に短い題名を出すには次のようにします．

```typ
#show: project.with(
  footer: grid(columns: (1fr, 1fr), [Author Name], align(right)[Short Title]),
  ...
)
```

// =============================================================
= 動的スライドと定理
<sec-dynamic>

== 段階的な表示

`#slide` の中で次の関数を使うと，1 つのスライドが複数のページ（サブスライド）に分かれ，めくるごとに内容が現れます．必要な枚数は自動で数えます．

#note[
  サブスライドの番号は *0 から* 始まります．1 枚目が 0 番，2 枚目が 1 番です．`#only(1)` は 2 枚目に出ます．
]

#table(
  columns: (auto, 1fr),
  [書き方], [表示されるページ],
  [`#only(2)[...]`], [3 枚目だけ],
  [`#only((1, 3))[...]`], [2 枚目と 4 枚目],
  [`#onlya(2)[...]`], [3 枚目以降],
  [`#pause[...]`], [書いた順に 1 枚ずつ（1 つ目の pause は 2 枚目から）],
)

```typ
#slide(title: [段階的な表示])[
  - 最初から見えている
  #pause[- 2 枚目で現れる]
  #pause[- 3 枚目で現れる]
  #only(1)[2 枚目だけの注釈]
]
```

=== 見えていないときの扱い（`mode`）

各関数に `mode` を指定すると，まだ表示しない部分の扱いを変えられます．

#table(
  columns: (auto, 1fr),
  [`mode`], [見えていないときの扱い],
  [`none`（既定）], [何も描かない．後ろの内容が詰まる],
  [`"h"`], [見えないが場所は確保する．めくっても配置が動かない],
  [`"t"`], [薄く表示する（先に予告したいとき）],
)

=== CeTZ の図を段階的に描く

CeTZ のキャンバスの中では `conly` を使います．キャンバス全体を `context` で囲みます．

```typ
#context cetz.canvas({
  import cetz.draw: *
  rect((0, 0), (4, 3), name: "box")
  conly(1, circle("box.center", radius: 1))          // 2 枚目だけ
  conly((2, 3), line("box.south-west", "box.north-east"))
})
```

== 定理と証明

```typ
#theorem(title: "存在定理")[本文]
#prop[命題の本文]
#lemma[補題]   #cor[系]   #claim[主張]
#definition[定義]   #assumption[仮定]
#theorem(kind: "定理")[種類の名前は自由に変えられる]
#proof[証明の本文]
```

番号は種類（`kind`）ごとに 1, 2, 3, … と自動で付きます．動的スライドで同じ定理が何枚に出ても，番号は 1 回分しか進みません．

参照したいときだけ `label` を付け，本文から `@ラベル` で参照します．参照は「Theorem 2」のように表示され，クリックするとその定理へ飛びます．

```typ
#theorem(label: "main")[主定理]
@main より次が言える．
```

== 箱

番号の付かない箱には `bbox` を使います．色を指定しなければテーマの色になります．

```typ
#bbox(title: "まとめ")[箱の中身]
#bbox(title: "注意", title_color: white, boxcolor: red)[色を指定した箱]
```

// =============================================================
= 便利機能
<sec-extra>

== 進捗表示

`progress-bar: true` にすると，発表がどこまで進んだかを表示します．表示の仕方はテーマごとに違います（@sec-theme-list）．付録では表示しません．

== 節の区切りスライド

`section-slides: true` にすると，`=` の見出しの前に，節の題名と節の一覧（今の節を強調）だけのスライドが自動で入ります．節の多い長い発表で，今どこにいるかを示すのに便利です．区切りスライドはスライド番号に数えません．

== ハンドアウト

`handout: true` にすると，動的スライドを「全部表示した状態」の 1 枚にまとめて出力します．同じソースから配布・印刷用の PDF が作れます．

```typ
#show: project.with(handout: true, ...)
```

== 付録

`#show: appendix` と書くと，それ以降が付録になります．

- スライド番号は A1, A2, … となり，本編の番号（「3/14」の 14）には数えません．
- 見出し番号は A, B, … になり，ヘッダーの節一覧も付録の節だけに切り替わります．
- 目次に付録も載せたいときは `#slide-outline(appendix: true)` を使います．

質疑応答用の予備スライドに便利です．本編と付録の間は，ボタンで行き来できます．

```typ
= 主結果
詳しい証明は付録へ #button(<proof-detail>)[付録へ]

#show: appendix

= 証明の詳細
<proof-detail>
...
#return-button(<main-result>)       // 「戻る」ボタン
```

== 重ねて出す板（`popup`）
<sec-popup>

`#popup` は，本文の上に板を重ねて，補足や追加の情報を出す機能です．本文の配置は動かしません．表示するサブスライドは `only` / `onlya` と同じ番号で指定します（@sec-dynamic）．

```typ
#slide(title: [推定結果])[
  - 係数はすべて有意
  - 頑健性チェックも同様
  #popup(on: 1, title: [補足：識別の仮定])[       // 2 枚目だけ
    操作変数は誤差項と無相関であると仮定する．
  ]
  #popup(from: 2, pos: bottom + right, width: 40%, dim: true)[  // 3 枚目以降
    データ：2010–2020 年の 47 都道府県パネル
  ]
]
```

#table(
  columns: (auto, auto, 1fr),
  [引数], [既定値], [内容],
  [`on`], [`none`], [表示するサブスライド（整数か配列）．`only` と同じ],
  [`from`], [`none`], [この番号以降に表示．`onlya` と同じ．`on` も `from` も無ければ常に表示],
  [`title`], [`none`], [見出し],
  [`icon`], [`none`], [見出しの前のアイコン（`fa-icon("lightbulb")` など）],
  [`pos`, `dx`, `dy`], [`center + horizon`], [置く場所．`place` と同じ指定],
  [`width`], [`70%`], [幅],
  [`dim`], [`false`], [`true`（または `30%` などの割合）で後ろの本文を暗くする],
  [`fill`, `stroke`, `accent`], [`auto`], [色を個別に変えたいとき],
  [`style`], [`auto`], [板の描き方を個別に差し替える関数（@sec-theme-make の `popup_theme` と同じ形）],
  [`handout`], [`false`], [`true` にするとハンドアウトでも描く],
)

`#only(1, popup[...])` のように，今までの書き方と組み合わせても使えます．ハンドアウト（`handout: true`）では本文を隠さないよう，既定では板を描きません．

板のデザインはテーマごとに違います（黒板に磁石で留めた紙，付箋，ネオンのウィンドウ，巻物，ホーロー看板など）．

#note[*テーマごとの板．* 新機能の見本（`docs/gallery-extra.typ`）から．右下の小さな箱は次の `caution-box` です．]

#{
  let names = ("default-theme", "BlackBoard", "Simple", "Tropical", "StateTV", "Psychedelic", "Island", "Snowfall", "Frost", "Holiday", "Hatch", "Scroll", "Clay", "Hiiro", "Meiji", "Showa", "Cyber", "Space", "Oshogatsu", "Chocolate", "Notebook", "Sakura", "Washi", "Terracotta", "Protest")
  grid(
    columns: (1fr,) * 3,
    gutter: 6pt,
    ..names.map(n => stack(spacing: 2pt, box(stroke: .5pt + gray.lighten(30%), image("themes-extra/" + n + ".pdf", page: 2, width: 100%)), align(center, text(8pt, fill: gray.darken(30%), n)))),
  )
}

== 隅の注意書き（`caution-box`）
<sec-caution>

スライドの隅に小さな注意書きを置きます．「前回からの変更点」などに便利です．板（`popup`）と同じく，デザインはテーマごとに違います（黒板のチョークの走り書き，ノートの鉛筆書き，ログ行，荷札，落款付きの短冊など）．

```typ
#caution-box[前回からの変更点：推定方法を修正]
#caution-box(pos: top + right, dy: 40pt, icon: none)[...]   // 印なし
```

#table(
  columns: (auto, auto, 1fr),
  [引数], [既定値], [内容],
  [`pos`, `dx`, `dy`], [`bottom + right`, `-12pt`, `12pt`], [置く場所．フッターや進捗表示と重なるときは `dy` を負にする],
  [`width`], [`auto`], [幅],
  [`icon`], [`auto`], [印．`auto` ならテーマの印，`none` で消す．Washi と Scroll では落款の中の字になる],
  [`fill`, `stroke`, `accent`], [`auto`], [色を個別に変えたいとき],
  [`style`], [`auto`], [描き方を個別に差し替える関数（@sec-caution-theme の `caution_theme` と同じ形）],
)

#note[*テーマごとの注意書き．* 新機能の見本（`docs/gallery-extra.typ`）の右下を切り出したものです．]

#{
  let names = ("default-theme", "BlackBoard", "Simple", "Tropical", "StateTV", "Psychedelic", "Island", "Snowfall", "Frost", "Holiday", "Hatch", "Scroll", "Clay", "Hiiro", "Meiji", "Showa", "Cyber", "Space", "Oshogatsu", "Chocolate", "Notebook", "Sakura", "Washi", "Terracotta", "Protest")
  // 新機能の見本の右下だけを切り出す
  //   セルの幅 cw を測り，スライドを k 倍に拡大して，右端・下から 4〜20% の帯を写す
  let crop(n) = layout(sz => {
    let cw = sz.width
    let k = 1.9
    let (iw, ih) = (cw * k, cw * k * 9 / 16)
    let h = ih * .16
    block(stroke: .5pt + gray.lighten(30%), width: cw, height: h, clip: true, spacing: 0pt,
      place(top + left, dx: cw - iw, dy: -(ih * .96 - h), image("themes-extra/" + n + ".pdf", page: 2, width: iw, height: ih)))
  })
  grid(
    columns: (1fr,) * 3,
    gutter: 6pt,
    ..names.map(n => stack(spacing: 2pt, crop(n), align(center, text(8pt, fill: gray.darken(30%), n)))),
  )
}

== 段組み

```typ
#cols[左の列][右の列]                          // 同じ幅で 2 段
#cols(columns: (2fr, 1fr))[図][説明]           // 幅の比を指定
#cols[1 列目][2 列目][3 列目]                   // 3 段
#cols(gutter: 2em, align: horizon)[...][...]   // 間隔と縦の揃え方
```

// =============================================================
= テーマの自作
<sec-theme-make>

テーマは次のキーを持つ辞書です．既存のテーマは `src/themes.typ` にあります．

#table(
  columns: (auto, 1fr),
  [キー], [内容],
  [`slide_theme`], [各スライドのヘッダーを描く関数 `(title, now:, end:, color:, tcolor:, current-headings:, outline:) => content`],
  [`title_theme`], [タイトルスライドを描く関数 `(title:, authors:, institutions:, date:, color:, tcolor:, ..) => content`],
  [`page_theme`], [ページ全体の設定 `(footer:, body) => content`．背景や文字色をここで決める],
  [`default-color`], [強調色．箇条書きの記号，太字，定理の枠に使う],
  [`emph-color`], [定理の枠のタイトル文字の色],
  [`box-fill`（省略可）], [定理の枠の本文の背景色],
  [`accent-color`（省略可）], [区切りスライドと進捗表示の色（なければ `default-color`）],
  [`progress_theme`（省略可）], [進捗表示を描く関数 `(ratio, accent) => content`．座標はページ全体],
  [`section_theme`（省略可）], [区切りスライドを描く関数 `(it, color) => content`],
  [`button_theme`（省略可）], [ボタンを描く関数 `(body, color, tcolor) => content`],
  [`popup_theme`（省略可）], [`popup` の板を描く関数 `(body, title:, icon:, width:, accent:, fill:, stroke:) => content`（@sec-popup-theme）],
  [`caution_theme`（省略可）], [`caution-box` を描く関数 `(content, icon:, width:, accent:, fill:, stroke:) => content`（@sec-caution-theme）],
)

== 例：紺と橙のテーマ

`src/themes.typ` にある部品 `_header`（ヘッダー）と `_title-slide`（タイトル）を使うと，数行で作れます．

```typ
#import "lib.typ": *
#import "src/themes.typ": _header, _title-slide, _title-args

#let MyTheme = (
  slide_theme: (title, now: 0, end: 0, color: navy, tcolor: white,
                current-headings: 0, outline: false) => _header(
    title, now: now, end: end, outline: outline,
    outline-color: navy, current-headings: current-headings,
    title-fmt: t => text(size: 1.1em, fill: navy, t),
    rule: 3pt + orange,
  ),
  title_theme: (color: navy, tcolor: white, ..args) => _title-slide(
    .._title-args(args),
    title-fmt: t => text(fill: navy, t),
  ),
  page_theme: (footer: none, body) => {
    set page(fill: white, footer: footer)
    body
  },
  default-color: navy,
  emph-color: white,
)

#show: project.with(title: "自作テーマ", theme: MyTheme)
```

`_header` には，ほかに次の引数があります．

#table(
  columns: (auto, 1fr),
  [引数], [内容],
  [`number-fmt`], [スライド番号の描き方 `(now, end) => content`],
  [`rule`], [見出しの下の線の stroke，または好きな飾り線を返す関数 `() => content`],
  [`rule2`], [2 本目の細い線（二重線にしたいとき）],
  [`badge`], [線の右端に重ねて描くもの `(now, end) => content`],
  [`top`], [ヘッダー上端の余白],
  [`mark`], [`=` の見出しの左に付ける印．`auto`（強調色の ●），色（その色の ●），関数 `accent => content`，`none`（付けない）],
  [`mark-inside`], [`true` にすると印を `title-fmt` の内側に入れる（題名を帯で囲むテーマ用）],
)

== 板のデザイン（`popup_theme`）
<sec-popup-theme>

`popup_theme` は板全体（影や飾りを含む）を返す関数です．`width` は実寸（または `auto`），`fill` / `stroke` は利用者が指定した値（なければ `auto`）です．`src/popup.typ` の `_with-shadow`（板を測って影を敷き，上下に飾りを重ねる）と，`src/themes.typ` の `_pp-text`（見出しと本文を組む）を使うと短く書けます．

```typ
#import "src/popup.typ": _with-shadow
#import "src/themes.typ": _pp-text

#let my-popup(body, title: none, icon: none, width: auto,
              accent: navy, fill: auto, stroke: auto) = {
  let card = block(width: width, inset: 12pt, spacing: 0pt,
    fill: if fill == auto { white } else { fill },
    stroke: if stroke == auto { (top: 3pt + orange, rest: .8pt + navy) } else { stroke },
    _pp-text(body, title, icon, ink: black, head: navy))
  _with-shadow(card, dx: 3pt, dy: 3pt, radius: 0pt,
    over: s => place(dx: s.width - 10pt, dy: -5pt, circle(radius: 5pt, fill: orange)))
}

#let MyTheme = (..., popup_theme: my-popup)
```

== 隅の注意書きのデザイン（`caution_theme`）
<sec-caution-theme>

`caution_theme` は注意書きの箱を返す関数です．置く場所は `caution-box` の側で決めるので，箱そのものだけを描きます．`icon` は利用者の指定で，指定がなければ `auto` なので，テーマの好きな印を使います（`none` なら印を出さない）．`src/themes.typ` の `_ct`（印と本文を組む）と `_ct-mark`（`auto` / `none` / 中身から印を決める）を使うと短く書けます．

```typ
#import "src/themes.typ": _ct, _ct-mark

#let my-caution(content, icon: auto, width: auto, accent: navy,
                fill: auto, stroke: auto) = box(
  width: width, inset: (x: 9pt, y: 5pt), radius: 10pt,
  fill: if fill == auto { orange.lighten(80%) } else { fill },
  stroke: if stroke == auto { 1pt + orange } else { stroke },
  _ct(content, _ct-mark(icon, text(fill: orange)[▲]), ink: navy),
)

#let MyTheme = (..., caution_theme: my-caution)
```
