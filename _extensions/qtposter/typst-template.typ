// qtposter: 表題帯と，見出しごとの箱を描く．
// 箱は qtposter.lua が `#qt-box(heading: [...])[...]` として書き出す．

#let qt-accent = state("qt-accent", rgb("#1f4e79"))

// 見出しの帯と枠線を持つ箱．段をまたいで分かれてよい．
#let qt-box(heading: [], body) = context {
  let c = qt-accent.get()
  block(width: 100%, stroke: 0.1em + c, radius: 0.4em, below: 1em, breakable: true)[
    #block(width: 100%, fill: c, inset: (x: 0.6em, y: 0.35em), radius: (top: 0.3em), below: 0pt,
      text(fill: white, weight: "bold", size: 1.2em, heading))
    #block(width: 100%, inset: 0.6em, above: 0pt, body)
  ]
}

// 用紙ごとの本文の文字サイズ (font-size: を書かないときの既定)．
#let qt-sizes = (a0: 32pt, a1: 24pt, a2: 18pt, a3: 14pt, a4: 11pt)

#let qtposter(
  title: none,
  subtitle: none,
  authors: (),
  institutes: (),
  note: none,
  paper: "a0",
  flipped: false,  // true で横向き
  // 先頭から順に，入っている書体を使う (Windows・macOS・Linux)．
  font: ("Yu Gothic", "Hiragino Sans", "Noto Sans CJK JP"),
  font-size: auto,
  accent: rgb("#1f4e79"),
  logo: none,
  doc,
) = {
  let size = if font-size == auto { qt-sizes.at(paper, default: 32pt) } else { font-size }
  // 1ページに収まらないとき，1ページ目の上端と2ページ目以降に赤い注意書きを出す．
  // Typst は文書の側から警告を出せないので，紙面に書いて気づかせる．
  let overflow = context {
    let total = counter(page).final().first()
    if total > 1 {
      let here = counter(page).get().first()
      place(top + center, dy: 0.5 * size, block(fill: red, inset: 0.5em, radius: 0.3em,
        text(fill: white, weight: "bold", size: size,
          if here == 1 [qtposter overflow: 1ページに収まらず，#total ページになっている．文字か図を小さくする]
          else [qtposter overflow: ここから先は1ページ目に入りきらなかった中身])))
    }
  }
  set page(paper: paper, flipped: flipped, margin: 2 * size, numbering: none, columns: 1,
    foreground: overflow)
  set text(font: font, size: size, lang: "ja")
  set par(justify: true, leading: 0.7em)
  set columns(gutter: 1.2 * size)
  // Quarto は幅の無い画像を原寸で書き出すので，幅は qtposter.lua が 100% にする．
  set figure(gap: 0.4em)
  // コードは本文より一回り小さく (色つきのコードは em では大きさが変わらないので絶対値で)．
  // 書体は Typst 同梱の DejaVu Sans Mono のあとに和文書体 (コード中の和文のため)．
  show raw: set text(font: ("DejaVu Sans Mono",) + font, size: 0.8 * size)
  // 入れ子の記号 (既定の ‣) は和文書体に無く，欧文書体で組まれるので替える．
  set list(marker: ([•], [–]))
  show figure.caption: set text(size: 0.85em)
  // 表は上端・見出しの下・下端の3本だけ (Quarto が見出しの下に hline を入れる)．
  set table(stroke: (x, y) => (top: if y == 0 { 0.08em } else { none }), inset: 0.3em)
  show table: it => block(stroke: (bottom: 0.08em), inset: (bottom: 0.15em), it)
  qt-accent.update(accent)

  // 表題帯: 書いてあるものだけを行にして積む．
  let lines = (
    if title != none { text(size: 2.2em, weight: "bold", title) },
    if subtitle != none { text(size: 1.3em, subtitle) },
    if authors.len() > 0 { text(size: 1.1em, authors.join[・]) },
    if institutes.len() > 0 { institutes.join[・] },
    if note != none { text(size: 0.7em, note) },
  ).filter(x => x != none)
  if lines.len() > 0 or logo != none {
    let band = {
      set align(center)
      set text(fill: white)
      lines.join(linebreak())
    }
    block(width: 100%, fill: accent, inset: 1em, radius: 0.4em, below: 1em,
      if logo == none { band } else {
        grid(columns: (1fr, auto), align: horizon, column-gutter: 1em,
          band, image(logo, height: 4em))
      })
  }
  doc
}
