-- qtposter: `# 見出し` ごとに箱 (qt-box) を作り，段組みに流し込む．
--   `# 見出し {.break}` … その箱から次の段へ送る
--   `# 見出し {.full}`  … その箱だけ紙面の全幅に置く
--   `---` (区切り線)     … そこで段組みを閉じ，次の箱から新しい段組みを始める (新しい行)
-- ヘッダーの値 (用紙・書体など) は，ここで Typst の値に直して `qt-options` に入れる．
-- テンプレートに文字列のまま渡すと，`_` や `#` が Typst の記法として逃がされて壊れるため．

local stringify = pandoc.utils.stringify

local function raw(s) return pandoc.RawBlock("typst", s) end

-- 書き間違いは黙って既定値に落とさず，直し方の分かる文面で止める (行番号は付けない)．
local function fail(msg) error("[qtposter] " .. msg, 0) end

-- Typst の文字列リテラル．
local function typst_string(s)
  return '"' .. s:gsub('\\', '\\\\'):gsub('"', '\\"') .. '"'
end

-- Markdown の inline を Typst のマークアップで書き出す (強調を残し，記号は writer に逃がさせる)．
local function to_typst(inlines)
  local opts = pandoc.WriterOptions({ wrap_text = "none" })
  local s = pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "typst", opts)
  return (s:gsub("%s+$", ""))
end

-- ---------------------------------------------------------------------------
-- ヘッダー
-- ---------------------------------------------------------------------------

local PAPERS = { a0 = true, a1 = true, a2 = true, a3 = true, a4 = true }
local COLORS = {  -- Typst が名前で持つ色
  black = true, gray = true, silver = true, white = true, navy = true, blue = true,
  aqua = true, teal = true, eastern = true, purple = true, fuchsia = true, maroon = true,
  red = true, orange = true, yellow = true, olive = true, green = true, lime = true,
}

-- 文字列か配列で書ける値を，文字列の配列にそろえる．
-- 著者を Quarto の書き方 (`- name: ...`) で書いたときは name だけをとる．
local function strings(v)
  if v == nil then return {} end
  if pandoc.utils.type(v) ~= "List" then v = { v } end
  local out = {}
  for _, x in ipairs(v) do
    if pandoc.utils.type(x) == "table" and x.name ~= nil then x = x.name end
    out[#out + 1] = x
  end
  return out
end

local function paper_value(v)
  local p = stringify(v):lower()
  if not PAPERS[p] then fail(("paper は a0〜a4 のどれか (今は \"%s\")．"):format(stringify(v))) end
  return typst_string(p)
end

-- 向き．`orientation` は Quarto 自身が別の意味 (rows/columns) で使うので `poster-orientation` で受ける．
local function orientation_value(v)
  local o = stringify(v):lower()
  if o == "portrait" then return "false" end
  if o == "landscape" then return "true" end
  fail(("poster-orientation は portrait (縦) か landscape (横) (今は \"%s\")．"):format(stringify(v)))
end

local function size_value(v)
  local s = stringify(v):gsub("%s", "")
  if s:match("^%d+%.?%d*$") then return s .. "pt" end           -- 単位を省いたら pt
  if s:match("^%d+%.?%d*pt$") or s:match("^%d+%.?%d*mm$") then return s end
  fail(("font-size は 32pt のように書く (今は \"%s\")．"):format(stringify(v)))
end

local function color_value(v)
  local s = stringify(v):gsub("%s", ""):lower()
  local hex = s:gsub("^#", "")
  if hex:match("^%x%x%x$") or hex:match("^%x%x%x%x%x%x$") then return 'rgb("#' .. hex .. '")' end
  if COLORS[s] then return s end
  fail(("accent は \"#1a7a3c\" のような色の番号か，Typst の色の名前 (green など) で書く (今は \"%s\")．")
    :format(stringify(v)))
end

local function font_value(v)
  local names = {}
  for _, f in ipairs(strings(v)) do names[#names + 1] = typst_string(stringify(f)) end
  return "(" .. table.concat(names, ", ") .. ",)"
end

-- `columns` は Quarto 自身も使う (ページの段組みになる) ので，読み取ってから消す．
local function read_columns(meta)
  local v = meta.columns
  meta.columns = nil
  if v == nil then return 2 end
  local n = tonumber(stringify(v))
  if n == nil or n < 1 or n ~= math.floor(n) then
    fail(("columns は 1 以上の整数 (今は \"%s\")．"):format(stringify(v)))
  end
  return n
end

local function read_meta(meta)
  local opts = {}
  local function opt(key, name, conv)
    if meta[key] ~= nil then opts[#opts + 1] = name .. ": " .. conv(meta[key]) end
  end
  opt("paper", "paper", paper_value)
  opt("poster-orientation", "flipped", orientation_value)
  opt("font", "font", font_value)
  opt("font-size", "font-size", size_value)
  opt("accent", "accent", color_value)
  opt("poster-logo", "logo", function(v) return typst_string(stringify(v)) end)
  -- 1つも無いときは空にする (末尾のカンマごと書き出すので，テンプレートの側は置くだけ)．
  local text = #opts > 0 and (table.concat(opts, ", ") .. ",") or ""
  meta["qt-options"] = pandoc.RawInline("typst", text)
  meta["qt-author"] = pandoc.MetaList(strings(meta.author))
  meta["qt-institute"] = pandoc.MetaList(strings(meta.institute))
  return read_columns(meta)
end

-- ---------------------------------------------------------------------------
-- 画像: 図として置いた画像は，大きさの指定が無ければ箱の幅いっぱいにする．
-- Quarto は幅の無い画像を原寸 (pt) で書き出し，段からはみ出すため．
-- 文中の画像と，幅か高さを書いた画像には触らない．
-- ---------------------------------------------------------------------------

local function fill_width(img)
  if img.attributes.width == nil and img.attributes.height == nil then
    img.attributes.width = "100%"
  end
  return img
end

local function only_image(content)
  local img = nil
  for _, il in ipairs(content) do
    if il.t == "Image" and img == nil then img = il
    elseif il.t ~= "Space" and il.t ~= "SoftBreak" then return nil end
  end
  return img
end

local function widen_lone_image(blk)
  local img = only_image(blk.content)
  if img then fill_width(img); return blk end
end

local images = {
  Figure = function(fig)
    return fig:walk({ Image = fill_width })
  end,
  Para = widen_lone_image,
  Plain = widen_lone_image,
}

-- ---------------------------------------------------------------------------
-- 行末の改行: 和文が絡むときは詰める (Typst は改行を空白として組むため)．
-- 欧文どうしのときだけ空白を残す．
-- ---------------------------------------------------------------------------

local function is_cjk(cp)
  return cp ~= nil and ((cp >= 0x3000 and cp <= 0x9FFF) or (cp >= 0xF900 and cp <= 0xFAFF)
                        or (cp >= 0xFF00 and cp <= 0xFFEF))
end

local function edge(il, last)
  if il == nil then return nil end
  local s = stringify(il)
  if s == "" then return nil end
  local cps = {}
  for _, c in utf8.codes(s) do cps[#cps + 1] = c end
  return last and cps[#cps] or cps[1]
end

local softbreaks = {
  Inlines = function(ils)
    local out, changed = pandoc.Inlines({}), false
    for i, il in ipairs(ils) do
      if il.t == "SoftBreak" then
        changed = true
        if not (is_cjk(edge(ils[i - 1], true)) or is_cjk(edge(ils[i + 1], false))) then
          out:insert(pandoc.Space())
        end
      else
        out:insert(il)
      end
    end
    if changed then return out end
  end,
}

-- ---------------------------------------------------------------------------
-- 箱と段組み
-- ---------------------------------------------------------------------------

local function warn(msg) io.stderr:write("[qtposter] " .. msg .. "\n") end

local function layout(blocks, cols)
  local out = pandoc.List()
  local in_columns, in_box, boxes_in_columns = false, false, 0

  local function close_box()
    if in_box then out:insert(raw("]")); in_box = false end
  end
  local function set_columns(want)
    if in_columns == want then return end
    out:insert(raw(want and ("#columns(" .. cols .. ")[") or "]"))
    in_columns, boxes_in_columns = want, 0
  end

  for _, blk in ipairs(blocks) do
    if blk.t == "Header" and blk.level == 1 then
      close_box()
      local name = stringify(blk.content)
      local full = blk.classes:includes("full")
      local brk = blk.classes:includes("break")
      set_columns(not full)
      if brk and full then
        warn(("「%s」: {.full} の箱は段組みの外に出るので {.break} は要らない．"):format(name))
      elseif brk and boxes_in_columns == 0 then
        -- 段組みの最初の箱で段を送ると，左の段が丸ごと空く．
        warn(("「%s」: 段組みの最初の箱なので {.break} は無視する．"):format(name))
      elseif brk then
        out:insert(raw("#colbreak()"))
      end
      if not full then boxes_in_columns = boxes_in_columns + 1 end
      out:insert(raw("#qt-box(heading: [" .. to_typst(blk.content) .. "])["))
      in_box = true
    elseif blk.t == "HorizontalRule" then
      -- 上の行の段組みを閉じる．次の箱は新しい段組みの左の段から始まる．
      close_box()
      set_columns(false)
    else
      out:insert(blk)
    end
  end
  close_box()
  set_columns(false)
  return out
end

function Pandoc(doc)
  local cols = read_meta(doc.meta)
  doc = doc:walk(images):walk(softbreaks)
  doc.blocks = layout(doc.blocks, cols)
  return doc
end
