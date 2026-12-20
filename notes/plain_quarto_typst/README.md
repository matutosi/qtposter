# 素の Quarto + Typst で組んだ見本 (2026-12-20)

qtposter の拡張を使わず，`format: typst` に `include-in-header` で Typst を足すだけで組んだ A0・日本語の見本2本．
[`../survey_quarto_typst.md`](../survey_quarto_typst.md) の第8節の罠は，この2本を組んで確かめた．
**手を加えず，組んだときのまま置いてある**．

| ファイル | 内容 |
|---|---|
| `poster.qmd`・`poster.pdf` | 「Quarto + Typst でのポスターの作り方」を説明するポスター (2段組み) |
| `poster_io.qmd`・`poster_io.pdf` | 左に入力 (qmd に書くもの)・右に出力 (PDF での見え方) の早見表 (`:::: {layout-ncol=2}`) |

```bash
quarto render poster.qmd
quarto render poster_io.qmd
```

- **qtposter の見本ではない**ので，CI では組まない．
- Python のチャンクがあるので，`jupyter`・`matplotlib`・`numpy` が要る．
- 確認環境は Quarto 1.11.9 (PyPI の `quarto-cli`，同梱 Typst 0.15.1)・Linux．
  PDF は和文フォントを IPA ゴシックで代替して組んだもの (太字が出ていない)．
