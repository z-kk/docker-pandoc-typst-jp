--[[
  mermaid.lua — Render fenced code blocks tagged `mermaid` into images
                 using mermaid-cli (mmdc).

  Usage:
    pandoc input.md -t typst -o output.typ --lua-filter mermaid.lua

  Environment variables:
    MERMAID_FORMAT      Output format: svg (default), png or pdf.
    MERMAID_THEME       Mermaid theme: default, forest, dark, neutral.
    MERMAID_BACKGROUND  Background color for png (e.g. white).
    PUPPETEER_CONFIG    Path to a puppeteer config JSON, passed to mmdc via -p.
    MERMAID_CONFIG      Path to a mermaid config JSON, passed to mmdc via -c.
]]--

local FORMAT = os.getenv 'MERMAID_FORMAT' or 'svg'
if not ({svg = true, png = true, pdf = true})[FORMAT] then
  error('mermaid.lua: unsupported MERMAID_FORMAT: ' .. FORMAT)
end

local THEME = os.getenv 'MERMAID_THEME'
local BACKGROUND = os.getenv 'MERMAID_BACKGROUND' or 'transparent'
local PUPPETEER_CONFIG = os.getenv 'PUPPETEER_CONFIG'
local MERMAID_CONFIG = os.getenv 'MERMAID_CONFIG'

local function temporary_path(suffix)
  local path = os.tmpname()
  os.remove(path)
  return path .. suffix
end

local function build_args(infile, outpath, attrs)
  local args = {'-i', infile, '-o', outpath, '--quiet'}
  if PUPPETEER_CONFIG and PUPPETEER_CONFIG ~= '' then
    args[#args + 1] = '-p'
    args[#args + 1] = PUPPETEER_CONFIG
  end
  if MERMAID_CONFIG and MERMAID_CONFIG ~= '' then
    args[#args + 1] = '-c'
    args[#args + 1] = MERMAID_CONFIG
  end
  if THEME and THEME ~= '' then
    args[#args + 1] = '-t'
    args[#args + 1] = THEME
  end
  if BACKGROUND and BACKGROUND ~= '' then
    args[#args + 1] = '-b'
    args[#args + 1] = BACKGROUND
  end
  if FORMAT == 'png' then
    local w = tonumber(attrs.width)
    local h = tonumber(attrs.height)
    if w then
      args[#args + 1] = '-w'
      args[#args + 1] = tostring(math.floor(w))
    end
    if h then
      args[#args + 1] = '-H'
      args[#args + 1] = tostring(math.floor(h))
    end
  end
  return args
end

function CodeBlock(block)
  local is_mermaid = false
  for _, class in ipairs(block.classes) do
    if class == 'mermaid' then
      is_mermaid = true
      break
    end
  end

  if not is_mermaid then
    return nil
  end

  local input_path = temporary_path('.mmd')
  local output_path = temporary_path('.' .. FORMAT)

  local input = io.open(input_path, 'w')
  input:write(block.text)
  input:close()

  local args = build_args(input_path, output_path, block.attributes)
  local ok, result = pcall(pandoc.pipe, 'mmdc', args, '')
  os.remove(input_path)
  if not ok then
    io.stderr:write('[mermaid.lua] mmdc failed: ' .. result .. '\n')
    return nil
  end

  local rendered = io.open(output_path, 'r')
  if not rendered then
    io.stderr:write('[mermaid.lua] mmdc did not produce output file: ' .. output_path .. '\n')
    return nil
  end
  rendered:close()

  local image = pandoc.Image({}, output_path, '', block.attr)
  return pandoc.Para({ image })
end
