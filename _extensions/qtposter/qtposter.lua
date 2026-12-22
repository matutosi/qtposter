-- qtposter: `# 見出し` ごとに箱 (qt-box) を作り，段組みに流し込む．
--   `# 見出し {.break}` … その箱から次の段へ送る
--   `# 見出し {.full}`  … その箱だけ紙面の全幅に置く

local function raw(s) return pandoc.RawBlock("typst", s) end

-- 見出しの中身を Typst で書き出す (強調を残し，記号は writer に逃がさせる)．
local function to_typst(inlines)
  local opts = pandoc.WriterOptions({ wrap_text = "none" })
  local s = pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "typst", opts)
  return (s:gsub("%s+$", ""))
end

-- 文字列か配列で書けるヘッダーの値を，配列にそろえる．
local function as_list(v)
  if v == nil then return nil end
  if pandoc.utils.type(v) == "List" then return v end
  return pandoc.MetaList({ v })
end

-- Quarto は幅の無い画像を原寸 (pt) で書き出し，段からはみ出す．既定を段幅いっぱいにする．
function Image(img)
  if not img.attributes.width then
    img.attributes.width = "100%"
    return img
  end
end

-- 行末の改行は，和文が絡むときは詰める (Typst は改行を空白として組むため)．
-- 欧文どうしのときだけ空白を残す．
local function is_cjk(cp)
  return cp and ((cp >= 0x3000 and cp <= 0x9FFF) or (cp >= 0xF900 and cp <= 0xFAFF)
                 or (cp >= 0xFF00 and cp <= 0xFFEF))
end

local function edge(il, last)
  if il == nil then return nil end
  local s = pandoc.utils.stringify(il)
  if s == "" then return nil end
  local cps = {}
  for _, c in utf8.codes(s) do cps[#cps + 1] = c end
  return last and cps[#cps] or cps[1]
end

function Inlines(ils)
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
end

function Pandoc(doc)
  local meta = doc.meta
  -- `columns` は Quarto 自身も使う (ページの段組みになる) ので，読み取ってから消す．
  local cols = tonumber(pandoc.utils.stringify(meta.columns or "2")) or 2
  meta.columns = nil
  meta["qt-author"] = as_list(meta.author)
  meta["qt-institute"] = as_list(meta.institute)
  -- `#1f4e79` の `#` は Typst へ渡るときに逃がされるので，外して渡す．
  if meta.accent then
    meta.accent = pandoc.MetaString((pandoc.utils.stringify(meta.accent):gsub("^#", "")))
  end

  local out, open, box = pandoc.List(), false, nil
  local function close_box()
    if box then out:insert(raw("]")); box = nil end
  end
  local function set_columns(want)
    if open ~= want then
      out:insert(raw(want and ("#columns(" .. cols .. ")[") or "]"))
      open = want
    end
  end

  for _, blk in ipairs(doc.blocks) do
    if blk.t == "Header" and blk.level == 1 then
      close_box()
      local full = blk.classes:includes("full")
      set_columns(not full)
      if blk.classes:includes("break") and not full then out:insert(raw("#colbreak()")) end
      out:insert(raw("#qt-box(heading: [" .. to_typst(blk.content) .. "])["))
      box = true
    else
      out:insert(blk)
    end
  end
  close_box()
  set_columns(false)

  doc.blocks = out
  return doc
end
