#import "lib.typ": *
#import "@preview/cetz-plot:0.1.4": plot, chart

#show "．" : "。"

#show: project.with(
title:"Slide Title", //スライドのタイトル
authors: ("Author1", "Author 2"), //著者名
institutions: ("Nihon University",), //所属
math-font:"Fira Math", //数式フォント
size:24pt,
header-outline:true, //headingにアウトラインの表示(level1のみ)
header-number:true, //節番号を見出しに表示
//footer: [#table(columns:(1fr,1fr), stroke: (top:.1em+white,bottom:0em,left:0em, right:0em), [Authors Name],[Short Title])],
header-numbering_inf:2,
theme: Clay,
progress-bar: true, //画面下端に進捗バー
section-slides: false, //trueで節ごとに区切りスライド
handout: false, //trueで配布用（動的スライドを1枚にまとめる）
//margin:(right:20pt,top:10pt, left:20pt, bottom:10pt)
)
//Themeはいまのところ， BlackBoard, default-theme, Simple, Tropical, StateTV, Psychedelic, Island, Snowfall, Frost, Holiday, Hatch, Scroll, Clay, Hiiro, Meiji, Showa, Cyber, Space, Oshogatsu, Chocolate, Notebook, Sakura, Washi, Terracotta
// フォント（M PLUS 2，Font Awesome 6 Free）は README を参照．fonts フォルダに置いた場合は typst compile --font-path fonts main.typ

//これ以降を改変してください


= outline

#slide-outline()


= heading
<head>



- headingを使ってスライドを作ります．
  
  - 箇条書き

  - 箇条書き

  + 番号付きの箇条書き

  + 番号付きの箇条書き

= heading 2




headlineのレベル1のみが上のアウトラインに表示されます．

#slide(title:"スライドのタイトル")[
  
- `#slide` でスライドを作ることも可能です．タイトルはtitle, ラベルはslabelの引数を使います
#theorem(label:"lab")[
定理番号は自動で付きます．labelは参照したいときだけ付けてください（次のスライドで参照します）．
]
]

#slide(title:"スライドのタイトル",level:2)[

- レベルを下げると以下の通りです．
#theorem[
これは2番目の定理です．前の定理は @lab で参照できます．
]
]
 次のボタンは最初のスライドへ行くボタン #button(<head>)[button]

- 現在のスライド番号は #showslidenumber()
- ラベルを用いてスライド番号を参照可能 #showslidenumber(label:<head>)

#slide(title:"Dynamic Slide")[

- 動的なスライドは `#slide` を使ってください．
#only(1)[二枚目に登場]
#only((1,3))[２枚目と４枚目に登場]
#onlya(2)[3枚目以降に登場]  
#only(2,mode:"t")[
#theorem(label:"la", title:"すごい定理")[
動的スライドでも定理番号は変わりません
]]
#theorem(kind:"定理", label:"ru")[定理にも変えられる]
]


==

次のようなショートカットもできます．
#let 定理(label: none, body) = theorem(kind: "定理", label: label, body)
#定理(label:"ya")[定理です]


#metadata("sss") #label("aa")

#slide(title:[Pauseの設定1],level:2)[
スライドめくりの番号指定が面倒ならpauseも使えます． 
#pause[pause1]
#pause[pause2]

]

#slide(title:[Pauseの設定2],level:2)[
  pauseの設定も色々 a#pause(mode:"t")[pauseA]

#pause(mode:"h")[pauseB]

#pause(mode:"t")[#bbox(title:"ただの箱x")[PauseC]]

#bbox(title:"ただの箱",title_color:green,boxcolor:yellow)[箱の中身]


]

= 数式



$
a x^2+2b x+c\

F(x)= sum_(i =1 )^n f_i (x)
$




 #slide(title:[ 図(CeTZ)])[

// https://typst.app/universe/package/cetz/

//#context subslide_c.get() //debug用


//CeTZ Objectをdynamic slideにするときは次のようにする．
// 1. contextで囲む
// 2. 番号を指定してconlyで囲む. conly(指定番号, 内容)とする．

#context cetz.canvas({
  import cetz.draw: *
  rect((0, 0), (4, 3), name: "box")
  conly(1, circle("box.center", radius: 1, fill: yellow))
  conly((2, 3), line("box.south-west", "box.north-east", stroke: 3pt))
})
]





= 段組みと付録<columns-and-appendix>

#cols[
- `#cols[左][右]` で段組み
- 図と説明を並べるときに
][
- 幅は `columns: (2fr, 1fr)` で指定
- 間隔は `gutter`
]

付録のスライドへ飛ぶボタン #button(<app-detail>)[付録へ]

= 参考

#show link: underline
- other package for creating slides in Typst
  - Polylux: 
    - https://typst.app/universe/package/polylux
  - Touying: 
    - https://typst.app/universe/package/touying/

- #link("https://www.dropbox.com/scl/fi/dz8s2hgp0amouck2apboe/Typst_start.pdf?rlkey=sxr40yzonwuily952jqweaov4&st=0a6zlk55&dl=0")[Typstの使い方]


// ここから付録．スライド番号は A1, A2, … になり，本編の総数に数えません
#show: appendix

= 付録の例
<app-detail>

- 付録の節は見出し番号が A, B, … になります．
- `#slide-outline(appendix: true)` で目次にも載せられます．

#return-button(<columns-and-appendix>)
