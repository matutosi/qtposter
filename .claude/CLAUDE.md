# qtposter

**Quarto + Typst で学会用のポスターを作るプロジェクト** (2026-08-30 開始)．
まずは既存の作例を調べ，何ができていて何に困っているかを整理するところから始める．

- 親の管理は [todo/.claude/CLAUDE.md](../../.claude/CLAUDE.md)．**進捗はここが正**．
- 近い系統のプロジェクト (置き換えではなく別系統)
  - [acposter](../../acposter/.claude/CLAUDE.md): md → PDF の学術ポスター (pandoc + ヘッドレス Chrome，LaTeX 不使用)．
  - `../../docposter`: Quarto + `_extensions` でポスターを組む既存の一式 (`quarto-poster` 系)．
  - `../../ggposter`: R/ggplot2 でポスターを描く R パッケージ．

## 構成

| ファイル・ディレクトリ | 中身 |
|---|---|
| `_extensions/qtposter/` | Quarto の Typst 形式の拡張 (`_extension.yml`・`typst-template.typ`・`typst-show.typ`・`qtposter.lua`) |
| `template.qmd` | 雛形 (`quarto use template` でフォルダ名.qmd になる) |
| `example.qmd` | 使い方の見本 (左に書き方，右に結果) |
| `previews/` | 見本2本の PDF と縮小画像 |
| `README.md` | 使い方と書き方の約束 |
| `notes/survey_quarto_typst.md` | Quarto + Typst のポスター作例の調査・テンプレート比較・試作で踏んだ罠 |

**組版は自前の Typst (表題帯と箱) で行う** (2026-12-22 に peace-of-posters から切り替え．ユーザ指示)．

## 進捗状況

### 現在の状態

- 2026-12-22 (クラウドのセッション)
  **最小構成に作り直した** (ユーザ指示「全面的に作り直してもよい．qmd → Typst → PDF の
  テンプレートを提供できればよい」)．**2026-08-30・08-31 の「ユーザ確定」のうち，
  peace-of-posters を使う方針と，3系統 (acposter・ggposter) とヘッダー・配置を揃える方針を外した**．
  - **消したもの**: peace-of-posters (組むたびに packages.typst.org から取るので，
    オフラインやプロキシの下で組めなかった)・`grid:`・ヘッダーの別名・画像の救済・
    図の高さの上限・同名の見出しの検出・pwsh の単体テストと検算・見本4本 (`golf_course` を含む)．
  - **残したもの**: `# 見出し` = 箱・`{.break}`・`{.full}`・画像の幅の既定 100%・
    和文の行末の改行を詰める処理 (Typst 0.15 でも改行は約 2.5pt の空白になることを確かめた．
    判定は簡略にしたので，acposter などの写しとはもう同じではない)．
  - **`logo` は `poster-logo` に改名した**．Quarto 1.10 以降は `logo` をブランドのロゴとして
    処理し，テンプレートへは空のパスが渡る．
  - **書体は配列で既定を持つ** (Yu Gothic → Hiragino Sans → Noto Sans CJK JP)．
    CI で OS ごとに `-M font:` で差し替える必要が無くなった．
  - 拡張本体は Lua 約110行・Typst 約75行 (以前は Lua 377行・Typst 134行)．
  - `.quartoignore` で `previews/`・`notes/`・`.claude/` を `quarto use template` の対象から外した．
  - **検証**: Quarto 1.11.9 (Typst 0.15.1)・Noto Sans CJK JP で見本2本とも A0・1ページ．
    A1・差し色・ロゴ・`{.break}`・`{.full}`・見出しの強調・`#` の逃がしは検証用の原稿で確かめた．
  - **学名の斜体が出ない件は残っている** (和文書体に斜体が無いため．下の【判断待ち】)．

- 2026-09-02 (このセッション，MATUTOSI_DP)
  **ggposter・acposter と突き合わせて点検し，バグ10件を直してテストを新設した** (ユーザ指示)．
  指摘はすべて pandoc で実際に走らせて確かめてから直した．
  - **`tests/run_lua_tests.ps1` を新設** (acposter からの移植．40件通過)．
    **pandoc だけで走る**ので Quarto も Typst も Chrome も要らず，X280 の2台でも走る．
    ヘッダーの値を見るために `tests/meta_probe.tpl` を噛ませている (Typst の出力には出ないため)．
  - **書き間違いを黙って通していた箇所を止めた**: 座標が小数だと Lua の内部エラー，
    数値でないと黙って 0，同じ見出し名が2回あると `grid:` の経路で先の箱が黙って消える．
    いずれも acposter では既に押さえていたもの．
  - **見出しを `stringify` ではなく pandoc の Typst writer に書かせた**．
    `# *Rubus* の分布` の強調が落ち，`#` は逃がされないまま渡っていた．
  - **和文の行末の改行を詰めた** (acposter からの移植．積み残しの宿題)．
  - **`paper:` を受けるのに版面が `layout-a0` 決め打ち**だったので a0〜a4 から選ぶようにし，
    `quarto-required` を `>=1.5.0` に正した (1.4 では組めないのに 1.4 を許していた)．
  - **検算が CI を落とせるようにした**．警告を出すだけで常に成功していたので，
    ページ数が2でも緑だった．CI は単体テスト → 見本5本 (poster.qmd を含む) の順にし，
    検算は**いま組んだ PDF だけ**に渡す (古いコミット済みの PDF を見ていた)．
  - **検証**: 見本5本とも A0 縦・1ページ・和文フォント埋め込み．
    A1 の原稿を別に組んで，用紙と版面が合うことも確かめた．

- 2026-08-31 14:52 (MATUTOSI_DP) その6
  **表題帯を acposter に揃え，`poster_howto.qmd` を acposter と同じ箱立てにした** (ユーザ指示)．
  - **表題帯**: 中央揃えにし，著者と所属を**「氏名(所属)」の1行**にまとめた
    (`typst-template.typ` に `byline()` を足し，`typst-show.typ` は著者・所属を
    **配列で渡す**ように変えた．acposter の `make_byline` と同じ規則)．
  - **注記 (`note`) を表題帯の中へ移した** (`title-box` の `keywords:` 枠を借りる)．
    ページ下端の帯 (`pop.bottom-box`) は**やめた**．acposter・ggposter と見た目が揃い，
    紙面が詰まっても溢れない．
  - **`poster_howto.qmd` を acposter の `poster_howto.md` と同じ箱立て・同じ順**にした
    (2段組み・9箱)．コードの箱と姉妹ツールとの行き来の箱を落とし，写真の横並びを
    `{.full}` の全幅の箱にして3枚並べた．`{.break}` は qtposter 固有なので残した．
  - **1ページに収めるのに寸法を詰めた**: `font-size` 30→26pt，`fig-max-height: 12%`，
    写真は `{width=40%}`，救済の図は `{width=45%}`．
    写真を 55% のままにすると**2ページに溢れる** (実測)．
  - **検証**: 見本5本とも A0・1ページ．縮小画像4枚を作り直した．

- 2026-08-31 12:30 (このセッション，MATUTOSI_DP) その5
  **技術的な残り3件を実装した** (ユーザ指示)．これで acposter との機能差は無くなった．
  - **`{.full}` (全幅の箱)**: 段組みはテンプレートではなく**フィルタが塊ごとに掛ける**
    形に変え，`{.full}` の箱の前で段組みを閉じ，あとで開き直す．
    **段組みの塊は塊ごとに均等割りされる**ので，全幅の箱を中ほどに置くと縦が余る．
    見本では最後の箱に付けた．
  - **図の高さの上限**: `layout()` が返す「その箱に使える高さ」の割合で決める
    (既定 25%)．超える画像は `scale` で比を保って縮む．`fig-max-height:` で変えられる．
    縦長の画像で発火することを実機で確認した．
  - **表の体裁**: booktabs 調 (上端・見出しの下・下端の3本だけ．縦罫なし)．
  - **見本4本＋最小の見本はすべて1ページ**．`golf_course.qmd` は表と写真が多く，
    18pt まで下げて収めた．
  - README から**他プロジェクトの記載を落とした** (見本・現状と経緯・ライセンス)．
    ユーザ指示．姉妹ツールの話は「姉妹ツールとの行き来」に集約する．

- 2026-08-31 11:30 (このセッション，MATUTOSI_DP) その4
  **ライセンスと CI を3系統で揃えた** (ユーザ指示)．
  - **MIT の `LICENSE` を置いた** (ggposter は元から MIT)．README にも節を足した．
  - **CI を新設した** (`.github/workflows/test.yml`)．Ubuntu と macOS で
    Quarto 1.10.18 を入れ，見本4本を組み，`pdftotext` で中身を確かめ，
    `check_poster_pdf.ps1` で検算し，PDF を成果物として上げる．
  - **和文は `pdftotext` で抜き出せない** (Typst の PDF は CJK に ToUnicode を
    持たない)．目印は**欧文の文字列**にした (`boxes.lua`・`grid.boxes` など)．
  - **CI では和文フォントを差し替える**．見本は Yu Gothic だが，Ubuntu は
    Noto Sans CJK JP，macOS は Hiragino Sans を `-M font:` で渡す
    (`-M` の上書きが効くことは実機で確認した)．
  - **CI は Ubuntu・macOS とも初回から成功**．
  - **リポジトリを Public にした** (2026-08-31 ユーザ指示．GitHub Actions を
    回すため)．中身は架空のデータとプレースホルダー画像だけ．

- 2026-08-31 10:55 (このセッション，MATUTOSI_DP) その3
  **3系統で揃えられるものを揃えた** (ユーザ指示)．
  - **README の項目と順序**を3つ共通にした (つくれるもの → 前提 → 使い方 → 書き方の約束 →
    配置の決め方 → 見本 → 姉妹ツールとの行き来 → 構成 → 現状と経緯)．内容は揃えられないが，
    **どこに何が書いてあるかは揃う**．
  - **検算を足した** (`check_poster_pdf.ps1`)．acposter だけが持っていた項目．
    ページ数 (常に1)・用紙実寸・埋め込みフォントを見る．**出力の文言も acposter に揃えた**．
  - **画像の救済を移した** (`!` の付け忘れ)．`Link` フィルタで拡張子を見て画像に直す．
  - 残る差は `{.full}`・画像の高さの上限・表の体裁 (booktabs 調)・CI の4つ．

- 2026-08-31 09:45 (このセッション，MATUTOSI_DP) その2
  **見本を4本に揃えた** (ユーザ指示の1)．acposter の4本を基準に，`poster_howto.qmd`
  (機能の一巡り)・`poster_howto2.qmd` (入力と出力)・`golf_course.qmd` (実際に近い例) を新設し，
  `poster_grid.qmd` を `poster_howto3.qmd` に改名した．画像も acposter と同じものを置いた．
  - **Quarto 1.10 は `columns:` を自分のページ段組みとして使う**ことが分かった
    (`#set page(columns: 3)` が出て qtposter の段組みと**二重になり**，箱の幅が 1/9 になる)．
    `grid`・`orientation` と同じ**予約キーの衝突**．`boxes.lua` の `Meta` で `columns` を
    消してから渡すようにした．**流し込みの見本を目視していなかったので見落としていた**．
  - **注記の帯 (footer) をページの下端 (`page(footer:)`) へ移した**．本文の流れの最後に
    置くと，箱が紙面いっぱいのときに帯だけが2ページ目へ溢れる (golf_course で実際に発生)．
    帯の文字は本文の 0.6 倍にして，長い注記でも1行に収まるようにした．
  - ページ番号 (`numbering: none`) も消した (Quarto の既定で "1" が出ていた)．
  - **検証**: 5本とも 1 ページで組め，PNG に起こして目視確認．

- 2026-08-31 09:20 (このセッション，MATUTOSI_DP) その1
  **Quarto を 1.10.18 (Typst 0.15.1) へ上げ，`grid:` を `grid.cell` に置き換えた**
  (ユーザ指示の3)．ギロチン分割の制限 (縦にも横にも切れ目が無い配置は組めない) は無くなった．
  - **上げるだけでは動かなかった**．peace-of-posters 0.5.0 は Typst 0.12 で廃止された
    `locate()` を使っており，`error: only element functions can be used as selectors` で落ちる．
    **0.6.0 へ上げて解決**．0.6.0 では `title-box` の引数が `image:` → `logo:` に変わっている．
  - **これで qtposter は Quarto 1.5 以降が要る** (0.6.0 も `grid.cell` も Typst 0.11 以降)．
    **X280 の2台は 1.4 のままなので，そのままでは組めない** (次にやること に書いた)．
  - 古いギロチン分割の経路は**消した** (0.6.0 が 1.4 で動かない以上，到達しないため)．
    中身は git の履歴にある．
  - **この PC の PATH はまだ 1.4** (ユーザ領域の旧版が残っている)．書籍系
    (`write_book`・`writings`) を巻き込まないよう，PATH は動かしていない．
    qtposter を組むときは `C:\Program Files\Quarto\bin\quarto.exe` を明示して呼ぶ．
  - **検証**: `poster_grid.qmd`・`poster.qmd` とも 1.10 で組め，PNG に起こして目視確認
    (配置は従来と同じ)．中間 `.typ` に `grid.cell(x:…, y:…, colspan:…, rowspan:…)` が
    出ていることも確認．

- 2026-08-31 09:40 (x280-home)
  **`grid:` (座標で配置) と `subtitle`・`logo`・`accent` に対応した** (ユーザ指示の5・6)．
  - **Quarto 1.4 が同梱する Typst は 0.10 で `grid.cell` が無い**ことが分かった
    (実機で確認．`error: function grid does not contain field cell`)．
    colspan/rowspan が書けないので，**ギロチン分割**で組む — 箱をまたがない縦の
    切れ目を探して `#grid` の2列に分け，無ければ横の切れ目で上下に分け，再帰する．
    切れ目が1つも無い配置だけは組めないので，箱の名前を挙げてエラーにする．
    **Quarto を上げて Typst 0.11 以降になれば `grid.cell` の素直な対応に置き換えてよい**．
  - **`grid` も Quarto の予約キーだった** (`orientation` と同種)．
    `validate-yaml: false` を書けば通る．**キー名を変えると3つで揃わなくなる**ので，
    検証を切るほうを採った (README に明記)．
  - **差し色は `#` を落として渡す**．Typst の writer が補間した `#` を逃がすため，
    `rgb("#1a7a3c")` がそのままでは通らない
    (`error: color string contains non-hexadecimal letters`)．
    `boxes.lua` で先頭の `#` を落とし，`typst-show.typ` で `rgb("#" + "...")` と組む．
  - `subtitle`・`logo` は peace-of-posters の `title-box` の `subtitle:`・`image:` に渡す．
    差し色は `pop.update-theme(heading-box-args: ...)` で見出し帯だけ差し替える．
  - **検証**: 見本 `poster_grid.qmd` を新設し，PNG に起こして目視確認
    (はじめに=左2列，方法|調査地=横並び，まとめ=左2列，結果一覧=右列3行ぶん)．
    ロゴ・差し色も別途目視確認．書き間違い (重なり・名前の食い違い) が
    名指しで止まることも確認．`poster.qmd` は 397,349 bytes のまま変わらず．

- 2026-08-31 06:30 (このセッション，x280-home)
  **ggposter・acposter とヘッダーのキー名を揃えた** (ユーザ確定の 1・2・c)．
  3系統の比較は `todo/.claude/notes/poster_tools.md` にある．
  `boxes.lua` に `Meta` フィルタを足し，`author`/`institute`/`note`/`columns`/`font-size`
  を正として，従来の `poster-authors`・`institutes`・`footer`・`cols`・`size` を
  別名として受ける (内部で従来のキーへ寄せるので `typst-show.typ` は変更なし)．
  `poster.qmd` と README を正のキー名に書き換えた．
  **`size` を正にしないのは，ggposter が `size` を用紙の意味で使っているため**．
  - **検証**: 正のキー名で `poster.pdf` を作り直して**変更前と同じ 397,349 bytes**，
    旧キー名だけで書いた原稿と正のキー名だけで書いた原稿も**同じ 193,465 bytes**
    (PDF には時刻が入るのでハッシュは毎回変わる．大きさで見るのが正しい)．
  - **`orientation` は受けないことにした**．peace-of-posters の `layout-a0` が縦固定な
    うえ，**`orientation` は Quarto 自身が予約していて (値は `rows`/`columns`)，
    `landscape` と書くと Quarto の YAML 検証がフィルタより先に弾く**
    (警告を出そうとして気づいた)．README にも書いた．
  - **`grid:` は qtposter には無い**．ggposter と acposter では同じ書式なので，
    その2つの間では「移し替えの共通形」として使える．
  - **まだ揃っていないもの** (キー名ではなく機能の差): `subtitle`・ロゴ・差し色は
    qtposter に無い (ggposter にはある)．必要になったら `typst-template.typ` に足す．

- 2026-08-30 08:03 (このセッション，x280-home)
  **peace-of-posters を出発点にすると決め (ユーザ確定)，Quarto 拡張の最小版を作って A0 の
  日本語ポスターを1枚組めるところまで確かめた**．`# 見出し` = 箱，`{.break}` = 段送り，
  画像は既定で段幅いっぱい．検証3点 (日本語フォント・A0 の段組み・図) はすべて通った．
  踏んだ罠3つは notes に記録した (拡張は `template:` ではなく `template-partials:`，
  Quarto が画像を原寸 pt で焼き込む，`columns` は自動で段を分けない)．

- 2026-08-30 07:30 (x280-home)
  ディレクトリを作り `.claude/CLAUDE.md` を置いた．**Quarto + Typst のポスター作例の調査**に着手．

### 次にやること

**【決定 2026-08-30】出発点は peace-of-posters (ユーザ確定)**．
座標型の poster-syndrome は v0.1.0 の単発リリースで，中身が動く学会ポスターには
枠の手直しが残るため採らない．非対称が要る箇所は Typst 素の `grid` (`colspan`/`rowspan`) で足す．

- **【判断待ち 2026-09-02】学名などの斜体が出ない**．2026-09-02 に見出しの強調が
  Typst へ渡るように直したが，**組んだ PDF では斜体にならない**．
  本文の `*Rubus palmatus*` も同じで，**太字は出るのに斜体だけ出ない**．
  原因は `Yu Gothic` に斜体の書体が無く，Typst が他の書体で代替もしないため
  (フィルタの側は正しく `#emph[...]` を出していることを確認済み)．
  学名を斜体にするのは学会ポスターでは要るので，どう直すかを決める．
  - a. 欧文だけ斜体を持つ書体に落とす (`set text(font: (欧文, 和文))`)．欧文の見た目が変わる．
  - b. `show emph: it => box(skew(ax: -12deg, it))` で疑似斜体にする．
  - c. 斜体は使わない (現状のまま) と決めて README に書く．
  - **acposter・ggposter でも同じことが起きるかは未確認**．
- **【判断待ち 2026-09-02】行末の改行の判定が4か所に重複した**
  (`boxes.lua`・acposter の `poster.lua`・`build-abstract-pdf`・`build-slide-pdf`．約70行 × 4)．
  今回の穴が3か所に同時にあったのと同じ構図なので，**共有の lua に切り出すか，
  「触ったら全部直す」と各所に明記するか**を決める．
  いまは 2026-09-02 に `boxes.lua` の当該箇所へ**「どれか1つを直したら残りも直す」と
  書き添えただけ**で，機械的な歯止めは無い．
- **【2026-08-31】X280 の2台 (`x280-kwu`・`x280-home`) の Quarto を上げる**．
  qtposter は **Quarto 1.5 以降が要る**ようになった (peace-of-posters 0.6.0 も
  `grid.cell` も Typst 0.11 以降)．1.4 のままだと `poster.qmd` すら組めない．
  上げ方は `winget upgrade --id Posit.Quarto` (MATUTOSI_DP では 1.10.18 が入った)．
  **旧版がユーザ領域 (`AppData\Local\Apps\Quarto`) に残ると PATH はそちらを向く**ので，
  `quarto --version` で確かめる (向いていなければフルパスで呼ぶか，旧版を消す)．
- **【要判断】acposter (pandoc+Chrome) との棲み分け**．どちらを主にするかは未決．
- **【点検 2026-08-31】acposter と比べて足りないもの** (実際に組んで確かめた．
  検証用の qmd は残していない)．
  1. ~~`::: row` (画像の横並び)~~ → **`::: {layout-ncol=2}` で並ぶ** (2026-08-31 に確認．
     Quarto の記法をそのまま使う．見本 `poster_howto.qmd` で実演)．
  2. ~~`{.full}` (全幅の箱)~~ → **2026-08-31 に足した** (段組みを閉じて全幅で置き，開き直す)．
  3. ~~画像の救済が無い~~ → **2026-08-31 に足した** (`Link` フィルタ．acposter と同じ約束)．
  4. ~~画像の高さの上限~~ → **2026-08-31 に足した** (箱に使える高さの 25%．`fig-max-height:` で変更可)．
  5. ~~検算が無い~~ → **2026-08-31 に `check_poster_pdf.ps1` を足した**
     (ページ数・用紙実寸・埋め込みフォント．出力の文言は acposter に揃えた)．
  6. ~~表の体裁が pandoc 既定の全罫線~~ → **2026-08-31 に booktabs 調にした**．
  7. ~~見本が2本~~ → **2026-08-31 に4本へ揃えた** (acposter・ggposter と同じ内容・同じ順)．
  8. ~~CI が無い~~ → **2026-08-31 に足した** (`.github/workflows/test.yml`．
     Ubuntu・macOS で見本4本を組み，欧文の目印で中身を確かめ，検算まで走らせる)．
  - 動くことを確かめたもの: 表・箇条書き (入れ子も)・コードブロック (色つき)・
    画像・数式・`{.break}`・`grid:`・副題・ロゴ・差し色．
  - **向き (`orientation`) は仕様上できない** (peace-of-posters の layout-a0 が縦固定，
    かつ Quarto の予約キー)．
- **【決定 2026-08-31】独立リポジトリにした** (ユーザ確定)．`git init` ＋ GitHub `matutosi/qtposter`
  (**2026-08-31 に Private → Public**．CI を回すため)．
  親リポジトリは許可制の `.gitignore` なので，親からは追跡されない．
- 次の一手の候補: 非対称配置 (`grid` の `rowspan`) を md から書けるようにする，
  実データの原稿で1枚組んでフォントサイズの当たりを取る．
- 詳しくは [notes/survey_quarto_typst.md](../notes/survey_quarto_typst.md)．
