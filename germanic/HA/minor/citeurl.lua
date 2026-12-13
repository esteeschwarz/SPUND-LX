-- Run AFTER --citeproc
local MAX = 50  -- longest bare URL to show in full

function Link(el)
  -- 1. url = {[title](address)} in the .bib file
  local title, url = el.target:match("^%[(.-)%]%((.-)%)$")
  if title then
    el.target = url
    el.content = pandoc.Inlines(title)
    return el
  end
  -- 2. long bare URL: show only the domain
  local text = pandoc.utils.stringify(el.content)
  if #text > MAX and text:match("^https?://") and not text:match("doi%.org/") then
    local host = text:match("^https?://([^/?#]+)")
    el.content = pandoc.Inlines(host .. "/…")
    return el
  end
end