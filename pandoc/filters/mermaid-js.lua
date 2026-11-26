local has_mermaid = false

local function escape_html(str)
  return str
    :gsub("&", "&amp;")
    :gsub("<", "&lt;")
    :gsub(">", "&gt;")
    :gsub('"', "&quot;")
    :gsub("'", "&#39;")
end

function CodeBlock(block)
  if not block.classes:includes("mermaid") then
    return nil
  end

  has_mermaid = true

  return pandoc.RawBlock("html", string.format(
    '<pre class="mermaid">%s</pre>',
    escape_html(block.text)
  ))
end

function Pandoc(doc)
  if has_mermaid then
    doc.blocks:insert(
      pandoc.RawBlock("html", [[
<script type="module">
  import mermaid from "https://cdn.jsdelivr.net/npm/mermaid/dist/mermaid.esm.min.mjs";

  const isDarkMode = window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches;

  if (isDarkMode) {
    mermaid.initialize({ startOnLoad: true, theme: "dark" });
  } else {
    mermaid.initialize({ startOnLoad: true });
  }
</script>
]])
    )
  end

  return doc
end
