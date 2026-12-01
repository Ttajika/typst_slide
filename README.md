# tjkSlides

Typst 0.15.1 用の学術発表スライドテンプレート。

## 解説書

`docs/guide.pdf` に，テーマ一覧と全機能の使い方をまとめています。

## フォント

配布物にはフォントを含めていません（Typst Universe ではパッケージにフォントを同梱できないため）。次のフォントを入れてください。

| フォント | 用途 | 入手先 |
|---|---|---|
| M PLUS 2 | 本文・見出し | [Google Fonts](https://fonts.google.com/specimen/M+PLUS+2) |
| Font Awesome 6 Free | テーマの飾りのアイコン | [GitHub のリリース](https://github.com/FortAwesome/Font-Awesome/releases)（6.x の `fontawesome-free-6.x.x-desktop.zip` の `otfs` フォルダ） |

- パソコンにインストールするか，プロジェクト内の `fonts` フォルダに置いて `--font-path fonts` を付けてコンパイルします。Web アプリではプロジェクトにアップロードしてください。
- **M PLUS 2 が無くても文字化けはしません。** 警告が出たうえで，日本語は手元にある別の日本語フォントで表示されます。好きなフォントを使うなら `body-font:` と `sans-font:` で指定できます。
- **Font Awesome が必要なのは一部のテーマだけ**です（Tropical，StateTV，Psychedelic，Island，Snowfall，Frost，Holiday，Scroll の飾りと進捗表示）。default-theme，BlackBoard，Simple，Hatch，Clay，Hiiro，Meiji，Showa，Cyber，Space，Oshogatsu，Chocolate，Notebook，Sakura，Washi，Terracotta，Protest は無くても崩れません。

## 使い方

```sh
typst compile --font-path fonts main.typ
typst watch   --font-path fonts main.typ
```

VS Code (Tinymist) の場合は設定 `tinymist.fontPaths` に `fonts` を追加してください。

## 構成

| ファイル | 内容 |
|---|---|
| `main.typ` | サンプル（ここを編集してスライドを作る） |
| `lib.typ` | 入口。`#import "lib.typ": *` で全機能を読み込む |
| `src/config.typ` | 既定のフォント・色・パッケージのバージョン |
| `src/project.typ` | `#show: project.with(...)` の本体 |
| `src/dynamic.typ` | `slide`, `only`, `onlya`, `pause`, `conly` |
| `src/theorem.typ` | `theorem`, `prop`, `lemma`, …, `proof`, `bbox` |
| `src/navigation.typ` | `slide-outline`, `showslidenumber`, `button`, `return-button`, `appendix` |
| `src/layout.typ` | `cols`（段組み） |
| `src/themes.typ` | `default-theme`, `BlackBoard`, `Simple`, `Tropical`, `StateTV`, `Psychedelic`, `Island`, `Snowfall`, `Frost`, `Holiday`, `Hatch`, `Scroll`, `Clay`, `Hiiro`（ロゴ付きは `hiiro(logo: image("logo.png"))`）, `Meiji`, `Showa`, `Cyber`, `Space`, `Oshogatsu`, `Chocolate`, `Notebook`, `Sakura`, `Washi`, `Terracotta`, `Protest` |
| `fonts/` | 手元用のフォント置き場（配布物には含めない） |
| `docs/` | 解説書 `guide.pdf` とその元ファイル（`guide.typ`，テーマ見本 `gallery.typ`，`themes/`） |

## 便利機能

`#show: project.with(...)` に指定するもの：

| 引数 | 内容 |
|---|---|
| `handout: true` | 動的スライドを全部表示した 1 枚にまとめる（配布・印刷用） |
| `progress-bar: true` | 画面下端に発表の進捗バー（付録では非表示） |
| `section-slides: true` | `= 見出し` ごとに節の一覧付きの区切りスライドを入れる |

本文中で使うもの：

- `#cols[左][右]`：段組み。幅は `columns: (2fr, 1fr)`，間隔は `gutter: 1em`
- `#show: appendix`：これ以降を付録にする。番号は A1, A2, …，見出しは A, B, …。本編の総数には数えない
- `#slide-outline(appendix: true)`：目次に付録の節も載せる
- `#button(<label>)[付録へ]`，`#return-button(<label>)`：スライド間を行き来するボタン

