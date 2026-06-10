local Config = require("config")

local UiBubbles = {}

local function wrap_text(text, max_chars)
  local lines = {}
  local current = ""

  for word in string.gmatch(text, "%S+") do
    if #current == 0 then
      current = word
    elseif #current + 1 + #word <= max_chars then
      current = current .. " " .. word
    else
      lines[#lines + 1] = current
      current = word
    end
  end

  if #current > 0 then
    lines[#lines + 1] = current
  end
  if #lines == 0 then
    lines[1] = ""
  end

  return lines
end

function UiBubbles.draw(root, anchor_x, anchor_y)
  if not root.speech.active then
    return
  end

  local shown = string.sub(root.speech.text, 1, root.speech.visible)
  local lines = wrap_text(shown, Config.speech.max_chars_per_line)
  local longest = 0
  for _, line in ipairs(lines) do
    if #line > longest then
      longest = #line
    end
  end

  local w = math.max(48, longest * 6 + 14)
  local h = #lines * 12 + 10
  local x = anchor_x - math.floor(w * 0.5)
  local y = anchor_y - h - 48

  if x < 4 then
    x = 4
  end
  if x + w > Config.screen.w - 4 then
    x = Config.screen.w - w - 4
  end
  if y < 4 then
    y = 4
  end

  local c = Config.color
  gfx.rect_fill(x + 2, y + 3, w, h, c.dark_gray)
  gfx.rect_fill(x, y, w, h, c.white)
  gfx.rect(x, y, w, h, c.dark_purple)
  gfx.tri_fill(anchor_x - 4, y + h - 1, anchor_x + 8, y + h - 1, anchor_x, y + h + 8, c.white)
  gfx.line(anchor_x - 4, y + h - 1, anchor_x, y + h + 8, c.dark_purple)
  gfx.line(anchor_x + 8, y + h - 1, anchor_x, y + h + 8, c.dark_purple)

  for i, line in ipairs(lines) do
    gfx.text(line, x + 7, y + 6 + (i - 1) * 12, c.dark_purple)
  end
end

return UiBubbles
