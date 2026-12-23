// 雛形 (template.qmd) の「結果」の図 images/layout.png の元．作り直すとき: quarto typst compile --format png --ppi 150 layout.typ ../../images/layout.png
#set page(width: 12cm, height: 15.2cm, margin: 0.4cm, fill: white)
#set text(font: ("Noto Sans CJK JP", "Yu Gothic", "Hiragino Sans"), size: 13pt, fill: white, weight: "bold")
#let c = rgb("#228b22")
#let box_(name, h, note: none) = block(width: 100%, height: h, fill: c.lighten(85%), stroke: 1.2pt + c, radius: 4pt, below: 5pt, inset: 0pt)[
  #block(width: 100%, fill: c, inset: (x: 6pt, y: 4pt), radius: (top: 3pt), below: 0pt, name)
  #if note != none { align(center + horizon, block(inset: 4pt, text(fill: c, size: 10pt, weight: "regular", note))) }
]
#let row(left, right) = grid(columns: (1fr, 1fr), column-gutter: 6pt, left, right)
#block(width: 100%, height: 1.6cm, fill: c, radius: 4pt, below: 6pt, align(center + horizon, text(size: 16pt)[タイトル・著者]))
#row([#box_([背景], 2.2cm) #box_([目的], 1.6cm)], box_([結論], 3.85cm, note: [`{.break}` で右の段]))
#line(length: 100%, stroke: (paint: c, thickness: 1pt, dash: "dashed"))
#v(-4pt)
#align(right, text(fill: c, size: 9pt, weight: "regular")[`---` で下の行])
#v(-2pt)
#row(box_([方法], 4.6cm), [#box_([結果], 2.6cm, note: [`{.break}` で右の段]) #box_([考察], 1.9cm)])
#box_([補足資料], 1.7cm, note: [`{.full}` で全幅])
