# qtposter

qmd 原稿から学会ポスターの PDF を作る Quarto 拡張．
**qmd → Typst → PDF** で組むので，Quarto だけあればよい (LaTeX も Typst のパッケージも要らない)．

| 雛形 ([`template.qmd`](template.qmd)) | 全体の流れ ([`howto.qmd`](howto.qmd)) | 書き方と結果 ([`example.qmd`](example.qmd)) |
|---|---|---|
| [<img src="previews/template.png" width="250">](previews/template.pdf) | [<img src="previews/howto.png" width="250">](previews/howto.pdf) | [<img src="previews/example.png" width="250">](previews/example.pdf) |

## 使い方

Quarto 1.5 以降を入れておく．

```bash
mkdir poster && cd poster
quarto use template matutosi/qtposter   # 雛形・拡張・見本の画像を取ってくる (雛形は poster.qmd になる)
quarto render poster.qmd                # poster.pdf ができる
```

いまある原稿に拡張だけを入れるときは `quarto add matutosi/qtposter` とし，
ヘッダーに `format: qtposter-typst` と書く．

## ヘッダー

```yaml
title: "タイトル"
subtitle: "副題"
author: ["発表者 一郎", "共同 花子"]
institute: ["所属機関A", "所属機関B"]
note: "第00回 ○○学会 大会"
paper: a0            # a0〜a4．既定 a0
poster-orientation: landscape  # 横向き．既定は縦 (portrait)．`orientation` は Quarto が別の意味で使う
columns: 2           # 段数．既定 2
font-size: 32pt      # pt か mm．単位を省くと pt．省くと用紙に合わせる (a0 32pt，a1 24pt，a2 18pt，a3 14pt，a4 11pt)
font: "Yu Gothic"    # 省くと Yu Gothic → Hiragino Sans → Noto Sans CJK JP の順に，入っているものを使う
accent: "#228b22"    # 表題帯と見出しの色．"#rrggbb" か Typst の色の名前 (green など)
poster-logo: images/logo.png   # 表題帯の右に置く画像 (`logo` は Quarto が別の意味で使う)
format: qtposter-typst
```

すべて省略できる．`title`〜`note` は上端の表題帯に入る．
`author` は Quarto の書き方 (`- name: ...`) でもよい (名前だけを使う)．
書き間違い (`paper: b0`・`accent: darkgreen` など) は，直し方を書いたエラーで止まる．

**1ページに収まらないとき**は，1ページ目の上端と2ページ目以降に赤い注意書き
(「qtposter overflow: …」) が出る．文字 (`font-size`) か図の幅を小さくして組み直す．

## 本文の書き方

- **`# 見出し` が1つの箱**になり，次の `# ` までがその中身になる．箱は書いた順に段へ流し込まれる．
- **`# 見出し {.break}`** … その箱から次の段へ移る．
  Typst の段は「あふれたら次の段」なので，段の切れ目は自分で決める．
- **`# 見出し {.full}`** … その箱だけ紙面の全幅をとる (最後の「補足資料」など)．
- **`---` (区切り線)** … そこで段組みを閉じ，次の箱から新しい行の段組みを始める．
  「背景・目的の右に結論」のように，上の行と下の行で段の切れ目を別にしたいときに使う．
- 画像は既定で箱の幅いっぱい．`![説明](a.png){width=60%}` で変えられる．
  横に並べるときは `::: {layout-ncol=2}` で囲む．
- 和文の行末の改行は詰めて組まれるので，1文1行で書いてよい (欧文どうしの改行は空白になる)．
- 表・箇条書き・数式・R や Python のコードチャンクは，ふつうの Quarto の書き方のまま使える．

## 構成

| ファイル | 中身 |
|---|---|
| `_extensions/qtposter/typst-template.typ` | 表題帯と箱を描く Typst |
| `_extensions/qtposter/typst-show.typ` | ヘッダーの値を Typst へ渡す |
| `_extensions/qtposter/qtposter.lua` | `# 見出し` を箱にし，段組みに流し込む．画像の幅と和文の改行も扱う |
| `template.qmd` | 雛形 (中身は qtposter の紹介) |
| `howto.qmd`・`example.qmd` | 使い方の見本 (全体の流れ・書き方と結果の対応)．組んだ PDF と縮小画像は `previews/` |
| `.quartoignore` | `quarto use template` で取ってこないもの |
| `tests/` | テスト (`run.sh`・`features.qmd`・`probe.tpl`) |
| `notes/` | 調査と試作の記録 |

## テスト

```bash
bash tests/run.sh
```

- **フィルタ**: 小さな md を pandoc に通し，`qtposter.lua` が書き出す Typst とエラーの文面を確かめる (pandoc だけで走る)．
- **組版**: 見本3本 (雛形・全体の流れ・書き方と結果) と [`tests/features.qmd`](tests/features.qmd) (ヘッダーと本文の機能をひととおり使う) を Quarto で組み，1ページ・用紙・本文の文字を `pdfinfo`・`pdftotext` で確かめる．横向きと，1ページに収まらないときの注意書きも，その場で作る原稿で確かめる．Quarto か poppler が無ければ飛ばす．

CI (`.github/workflows/test.yml`) は Ubuntu と macOS でこれを走らせ，見本の PDF を成果物として上げる．

## ライセンス

MIT ([`LICENSE`](LICENSE))．
