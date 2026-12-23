#!/usr/bin/env bash
# qtposter のテスト．リポジトリのどこからでも `bash tests/run.sh` で走る．
#
#   1. フィルタ (qtposter.lua) … pandoc だけで走る．書き出す Typst とエラーの文面を見る．
#   2. 組版 … Quarto で見本3本と tests/features.qmd を組み，ページ数・用紙・本文の文字を見る．
#      横向きと，1ページに収まらないときの注意書きも，その場で作る原稿で確かめる．
#      Quarto か pdfinfo/pdftotext が無ければ飛ばす (QTPOSTER_REQUIRE_RENDER=1 なら失敗にする)．
#
# pandoc は Quarto に同梱のものを優先する (Quarto で組むときと同じ版で確かめるため)．
set -u

ROOT=$(cd "$(dirname "$0")/.." && pwd)
LUA="$ROOT/_extensions/qtposter/qtposter.lua"
TPL="$ROOT/tests/probe.tpl"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

if command -v quarto >/dev/null 2>&1; then PANDOC=(quarto pandoc); else PANDOC=(pandoc); fi

pass=0
fail=0
ok() { pass=$((pass + 1)); }
ng() { fail=$((fail + 1)); echo "FAIL: $1"; [ -n "${2:-}" ] && echo "$2" | sed 's/^/    | /'; }

# filter <名前> <md> [期待] ...
#   期待: "+文字列" は出力にある，"-文字列" は無い，"!文字列" はエラーで止まりその文面がある，
#         "~文字列" は警告 (標準エラー) にある，"N文字列=回数" は出てくる回数
filter() {
  local name=$1 md=$2; shift 2
  local out err code
  out=$(printf '%s\n' "$md" | "${PANDOC[@]}" -f markdown -t typst --template="$TPL" \
          --lua-filter="$LUA" 2>"$TMP/err")
  code=$?
  err=$(cat "$TMP/err")
  local e
  for e in "$@"; do
    local kind=${e:0:1} want=${e:1}
    case $kind in
      +) [[ $code -eq 0 && $out == *"${want}"* ]] && ok || ng "${name}: 出力に「${want}」が無い" "$out$err" ;;
      -) [[ $code -eq 0 && $out != *"${want}"* ]] && ok || ng "${name}: 出力に「${want}」がある" "$out$err" ;;
      !) [[ $code -ne 0 && $err == *"${want}"* ]] && ok || ng "${name}: 「${want}」で止まらない" "$out$err" ;;
      ~) [[ $err == *"${want}"* ]] && ok || ng "${name}: 警告「${want}」が無い" "$err" ;;
      N) local s=${want%=*} n=${want##*=} c
         c=$(grep -oF -- "${s}" <<<"$out" | wc -l | tr -d ' ')
         [[ ${c} -eq ${n} ]] && ok || ng "${name}: 「${s}」が ${c} 回 (期待 ${n} 回)" "$out" ;;
    esac
  done
}

H=$'---\ntitle: T\n---\n\n'

echo "== フィルタ (${PANDOC[*]})"

# --- 箱と段組み
filter "見出しが箱になる" "$H# A"$'\n\nx' \
  "+#columns(2)[" "+#qt-box(heading: [A])[" "+COLUMNS|NONE"
filter "段数" $'---\ncolumns: 3\n---\n\n# A' "+#columns(3)[" "+COLUMNS|NONE"
filter "見出しの前の文は段組みの外" "${H}前文"$'\n\n# A' "+前文"$'\n\n#columns(2)['
filter "見出しの無い原稿" "${H}本文だけ" "+本文だけ" "-#columns(" "-#qt-box("
filter "{.break} で段を送る" "$H# A"$'\n\n# B {.break}' "N#colbreak()=1"
filter "最初の箱の {.break} は無視" "$H# A {.break}"$'\n\n# B' "N#colbreak()=0" "~段組みの最初の箱"
filter "{.full} の箱は段組みの外" "$H# A"$'\n\n# B {.full}\n\n# C' \
  "N#columns(2)[=2" "+]"$'\n#qt-box(heading: [B])['
filter "{.full} 直後の {.break} は無視" "$H# A {.full}"$'\n\n# B {.break}' "N#colbreak()=0" "~「B」"
filter "{.full} に {.break} は要らない" "$H# A"$'\n\n# B {.full .break}' "N#colbreak()=0" "~{.full} の箱"
filter "区切り線で新しい行の段組みにする" "$H# A"$'\n\n# B {.break}\n\n---\n\n# C\n\n# D {.break}' \
  "N#columns(2)[=2" "N#colbreak()=2" "-line(" "+]"$'\n]\n#columns(2)[\n#qt-box(heading: [C])['
filter "最初の区切り線は何もしない" "${H}---"$'\n\n# A' "N#columns(2)[=1"
filter "2段目の見出しは箱にしない" "$H# A"$'\n\n## 小見出し' "N#qt-box(=1" "+== 小見出し"
filter "見出しの強調と記号" "$H# *Rubus* と #1" "+#emph[Rubus]" "+\\#1"

# --- 行末の改行
filter "和文の改行は詰める" "${H}和文である．"$'\n'"次の文" "+和文である．次の文"
filter "和文と欧文の境目も詰める" "${H}和文"$'\n'"Typst で" "+和文Typst で"
filter "欧文どうしは空白" "${H}line one"$'\n'"line two" "+line one line two"

# --- 画像
filter "単独の画像は幅いっぱい" "$H![図](a.png)" "+width: 100"
filter "説明の無い単独の画像も幅いっぱい" "$H![](a.png)" "+width: 100"
filter "幅の指定は残す" "$H![図](a.png){width=60%}" "+width: 60" "-width: 100"
filter "高さだけの指定に幅を足さない" "$H![図](a.png){height=3cm}" "+height: 3cm" "-width:"
filter "文中の画像は広げない" "${H}文中 ![](a.png) の画像" "-width:"

# --- ヘッダー
filter "オプションが無いとき" "$H# A" "+OPTIONS|"$'\n'
filter "用紙は小文字に" $'---\npaper: A1\n---\n' '+paper: "a1",'
filter "横向き" $'---\nposter-orientation: Landscape\n---\n' "+flipped: true,"
filter "縦向き" $'---\nposter-orientation: portrait\n---\n' "+flipped: false,"
filter "単位の無い文字サイズは pt" $'---\nfont-size: 30\n---\n' "+font-size: 30pt,"
filter "文字サイズ (mm)" $'---\nfont-size: 9mm\n---\n' "+font-size: 9mm,"
filter "色の番号" $'---\naccent: "#1A7A3C"\n---\n' '+accent: rgb("#1a7a3c"),'
filter "色の番号 (3桁)" $'---\naccent: "#f80"\n---\n' '+accent: rgb("#f80"),'
filter "色の名前" $'---\naccent: green\n---\n' "+accent: green,"
filter "ロゴの _ を逃がさない" $'---\nposter-logo: img/my_logo.png\n---\n' '+logo: "img/my_logo.png",'
filter "書体は配列で" $'---\nfont: "Yu Gothic"\n---\n' '+font: ("Yu Gothic",),'
filter "書体を並べる" $'---\nfont: ["A", "B"]\n---\n' '+font: ("A", "B",),'
filter "著者 (文字列)" $'---\nauthor: "山田 太郎"\ninstitute: "大学"\n---\n' \
  "+AUTHORS|[山田 太郎]" "+INSTITUTES|[大学]"
filter "著者 (name の形)" $'---\nauthor:\n  - name: A\n  - name: B\n---\n' "+AUTHORS|[A][B]"

# --- 書き間違いは止める
filter "用紙の書き間違い" $'---\npaper: b0\n---\n' "!paper は a0〜a4"
filter "文字サイズの書き間違い" $'---\nfont-size: big\n---\n' "!font-size は 32pt"
filter "色の書き間違い" $'---\naccent: darkgreen\n---\n' "!accent は"
filter "段数の書き間違い" $'---\ncolumns: 1.5\n---\n' "!columns は 1 以上の整数"
filter "向きの書き間違い" $'---\nposter-orientation: yoko\n---\n' "!poster-orientation は portrait"

# --- 組版
echo "== 組版"
if ! command -v quarto >/dev/null 2>&1 || ! command -v pdfinfo >/dev/null 2>&1 \
   || ! command -v pdftotext >/dev/null 2>&1; then
  if [ "${QTPOSTER_REQUIRE_RENDER:-0}" = 1 ]; then
    ng "組版: quarto・pdfinfo・pdftotext が要る"
  else
    echo "skip: quarto・pdfinfo・pdftotext のどれかが無いので組版は飛ばす"
  fi
else
  cp -r "$ROOT/_extensions" "$ROOT/images" "$ROOT/template.qmd" "$ROOT/howto.qmd" "$ROOT/example.qmd" \
        "$ROOT/tests/features.qmd" "$TMP/"
  # render <qmd> <用紙> [本文にある文字列 ...]
  #   ページ数は1のはず (pages=2 render ... で変えられる)．1ページなら，はみ出しの注意書きは出ない．
  #   landscape=1 render ... なら横向き (幅 > 高さ) を確かめる．
  render() {
    local qmd=$1 paper=$2; shift 2
    local pdf="$TMP/${qmd%.qmd}.pdf" log
    if ! log=$(cd "$TMP" && quarto render "${qmd}" 2>&1) || [ ! -f "$pdf" ]; then
      ng "${qmd}: 組めない" "$(tail -20 <<<"$log")"; return
    fi
    local pages size text
    pages=$(pdfinfo "$pdf" 2>/dev/null | awk '/^Pages:/{print $2}')
    size=$(pdfinfo "$pdf" 2>/dev/null | awk -F': *' '/^Page size:/{print $2}')
    local want=${pages_want:-1}
    [ "${pages}" = "${want}" ] && ok || ng "${qmd}: ${pages} ページ (${want}ページのはず)"
    [[ ${size} == *"(${paper})"* ]] && ok || ng "${qmd}: 用紙が ${paper} でない (${size})"
    if [ "${landscape:-0}" = 1 ]; then
      awk '{exit !($1 > $3)}' <<<"${size}" && ok || ng "${qmd}: 横向きでない (${size})"
    fi
    text=$(pdftotext "$pdf" - 2>/dev/null)
    if [ "${want}" = 1 ]; then
      [[ $text != *"qtposter overflow"* ]] && ok || ng "${qmd}: 1ページなのにはみ出しの注意書きがある"
    fi
    local w
    for w in "$@"; do
      [[ $text == *"${w}"* ]] && ok || ng "${qmd}: 本文に「${w}」が無い" "$text"
    done
    echo "  ${qmd}: ${pages} page, ${size}"
  }
  render template.qmd A0 "qtposter"
  render howto.qmd A0 "qtposter" "quarto use template matutosi/qtposter" "quarto render poster.qmd"
  render example.qmd A0 "qtposter"
  render features.qmd A1 "Feature check" "Alice Example" "Example Univ." "Footnote line" \
    "Preamble before the first box." "Box Rubus #1" "和文の段落は改行を詰める．" \
    "English line one line two." "Full width box." "The end."

  # 横向き
  printf -- '---\ntitle: Landscape\npaper: a1\nposter-orientation: landscape\nformat: qtposter-typst\n---\n\n# A\n\nok\n' \
    >"$TMP/landscape.qmd"
  landscape=1 render landscape.qmd A1 "Landscape"

  # はみ出し: 2ページになり，1ページ目と2ページ目に注意書きが出る
  { printf -- '---\ntitle: Overflow\npaper: a4\nformat: qtposter-typst\n---\n\n'
    for i in $(seq 1 60); do printf '# Box %d\n\nLorem ipsum dolor sit amet.\n\n' "$i"; done
  } >"$TMP/overflow.qmd"
  pages_want=2 render overflow.qmd A4 "qtposter overflow: 1"
  c=$(pdftotext "$TMP/overflow.pdf" - 2>/dev/null | grep -c "qtposter overflow")
  [ "$c" = 2 ] && ok || ng "overflow.qmd: 注意書きが ${c} か所 (2か所のはず)"
fi

echo "== $pass 件通過，$fail 件失敗"
[ "$fail" -eq 0 ]
