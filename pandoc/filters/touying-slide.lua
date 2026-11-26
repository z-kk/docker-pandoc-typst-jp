local SLIDE_TP_FILE = "/usr/local/share/pandoc/templates/touying-slide.typ"

function Pandoc(doc)
  if not FORMAT:match("typst") then
    return doc
  end

  local fh = io.open(SLIDE_TP_FILE, "r")
  if fh == nil then
    io.stderr:write("[touying-slide.lua] Failed to open template file: " .. SLIDE_TP_FILE .. "\n")
    return doc
  end
  local code = fh:read("*a")
  fh:close()

  local raw = pandoc.RawBlock("typst", code)
  doc.blocks:insert(1, raw)

  return doc
end
