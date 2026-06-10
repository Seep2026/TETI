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

local function draw_bar(x, y, w, value, max_value, fill_color)
  local c = Config.color
  local ratio = clamp(value / max_value, 0, 1)
  gfx.rect(x, y, w, 5, c.dark_purple)
  gfx.rect_fill(x + 1, y + 1, math.floor((w - 2) * ratio), 3, fill_color)
end

function Hud.draw(root, _dt)
  local c = Config.color
  local cfg = Config.hud
  local x = cfg.x
  local y = cfg.y
  local h = 20

  gfx.rect_fill(x + 2, y + 2, cfg.w, h, c.dark_gray)
  gfx.rect_fill(x, y, cfg.w, h, c.dark_blue)
  gfx.rect(x, y, cfg.w, h, c.light_gray)
  gfx.px(x + 7, y + 8, c.yellow)
  gfx.text(root.main, x + 13, y + 5, c.white)

  local hunger_color = c.green
  if root.hunger <= Config.hunger.critical_threshold then
    hunger_color = c.red
  elseif root.hunger <= Config.hunger.low_threshold then
    hunger_color = c.yellow
  end
  draw_bar(x + cfg.w - cfg.bar_w - 8, y + 8, cfg.bar_w, root.hunger, Config.hunger.max, hunger_color)

  gfx.text(root.weather.kind .. " " .. tostring(math.floor(root.weather.temp_c)) .. "c", cfg.corner_x, cfg.corner_y, c.white)
  gfx.text(root.time.phase, cfg.corner_x + 58, cfg.corner_y, c.light_gray)
end

return Hud
