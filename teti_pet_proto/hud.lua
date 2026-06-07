local Config = require("config")

local Hud = {}

local function clamp(v, lo, hi)
  if v < lo then
    return lo
  end
  if v > hi then
    return hi
  end
  return v
end

local function short_text(text, max_len)
  if #text <= max_len then
    return text
  end
  return string.sub(text, 1, max_len - 1) .. "."
end

local function draw_bar(x, y, w, value, max_value, fill_color)
  local c = Config.color
  local ratio = clamp(value / max_value, 0, 1)
  gfx.rect(x, y, w, 5, c.dark_purple)
  gfx.rect_fill(x + 1, y + 1, math.floor((w - 2) * ratio), 3, fill_color)
end

local function tokens_text(tokens)
  if type(tokens) ~= "table" then
    return tostring(tokens)
  end
  if tokens.limit and tokens.limit > 0 then
    return tostring(math.floor(tokens.used)) .. "/" .. tostring(math.floor(tokens.limit))
  end
  return tostring(math.floor(tokens.used or 0))
end

function Hud.draw(root, _dt)
  local c = Config.color
  local cfg = Config.hud
  local x = cfg.x
  local y = cfg.y

  gfx.rect_fill(x + 2, y + 2, cfg.w, 48, c.dark_gray)
  gfx.rect_fill(x, y, cfg.w, 48, c.dark_blue)
  gfx.rect(x, y, cfg.w, 48, c.light_gray)
  gfx.text("TETI", x + 6, y + 5, c.white)
  gfx.text(root.main, x + 44, y + 5, c.yellow)
  gfx.text(short_text(root.task, 17), x + 6, y + 17, c.light_gray)
  gfx.text(root.weather.kind .. " " .. tostring(math.floor(root.weather.temp_c)) .. "c", x + 6, y + 29, c.white)
  gfx.text(root.time.phase, x + 70, y + 29, c.light_gray)

  local hunger_color = c.green
  if root.hunger <= Config.hunger.critical_threshold then
    hunger_color = c.red
  elseif root.hunger <= Config.hunger.low_threshold then
    hunger_color = c.yellow
  end
  draw_bar(x + 62, y + 40, cfg.bar_w, root.hunger, Config.hunger.max, hunger_color)
  gfx.text("tok " .. tokens_text(root.tokens), x + 6, y + 40, c.light_gray)
end

return Hud
