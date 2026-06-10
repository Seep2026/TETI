local Config = require("config")

local Scene = {}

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

local function draw_floor()
  local c = Config.color
  gfx.rect_fill(0, Config.scene.floor_y, Config.screen.w, Config.screen.h - Config.scene.floor_y, c.dark_purple)
  for x = 0, Config.screen.w, 24 do
    gfx.line(x, Config.scene.floor_y, x + 16, Config.screen.h, c.dark_blue)
  end
end

local function draw_table()
  local c = Config.color
  local t = Config.scene.table

  gfx.rect_fill(t.x + 4, t.y + 6, t.w, t.h, c.dark_purple)
  gfx.rect_fill(t.x, t.y, t.w, t.h, c.brown)
  gfx.rect_fill(t.x, t.y, t.w, 4, c.orange)
  gfx.line(t.x + 6, t.y + t.h - 3, t.x + t.w - 8, t.y + t.h - 3, c.dark_purple)
  gfx.rect_fill(t.x + 13, t.y + t.h, 7, t.leg_h, c.brown)
  gfx.rect_fill(t.x + t.w - 22, t.y + t.h, 7, t.leg_h, c.brown)
  gfx.rect_fill(t.x + 12, t.y + t.h + t.leg_h - 2, 10, 3, c.dark_purple)
  gfx.rect_fill(t.x + t.w - 23, t.y + t.h + t.leg_h - 2, 10, 3, c.dark_purple)
end

local function draw_food_bowl(root)
  local c = Config.color
  local bowl = Config.scene.bowl
  local hunger = clamp(root.hunger / Config.hunger.max, 0, 1)
  local fill_h = math.floor((bowl.h - 6) * hunger)
  local fill_y = bowl.y + bowl.h - 4 - fill_h
  local fill_color = c.green

  if root.hunger <= Config.hunger.critical_threshold then
    fill_color = c.red
  elseif root.hunger <= Config.hunger.low_threshold then
    fill_color = c.yellow
  end

  gfx.rect_fill(bowl.x + 2, bowl.y + 2, bowl.w, bowl.h, c.dark_purple)
  gfx.tri_fill(bowl.x, bowl.y + 4, bowl.x + bowl.w, bowl.y + 4, bowl.x + bowl.w - 5, bowl.y + bowl.h, c.orange)
  gfx.tri_fill(bowl.x, bowl.y + 4, bowl.x + 5, bowl.y + bowl.h, bowl.x + bowl.w - 5, bowl.y + bowl.h, c.orange)
  gfx.rect(bowl.x, bowl.y + 4, bowl.w, bowl.h - 4, c.dark_purple)

  if fill_h > 0 then
    gfx.rect_fill(bowl.x + 6, fill_y, bowl.w - 12, fill_h, fill_color)
    gfx.line(bowl.x + 6, fill_y, bowl.x + bowl.w - 7, fill_y, c.white)
  end

  gfx.text("bowl", bowl.x + 7, bowl.y + 4, c.dark_purple)
end

local function draw_monitor(root)
  local c = Config.color
  local m = Config.scene.monitor
  local screen_color = c.dark_blue

  if root.main == "working" then
    screen_color = math.sin(root.elapsed * 8) > 0 and c.dark_green or c.dark_blue
  elseif root.main == "rate_limited" then
    screen_color = c.red
  elseif root.main == "sleeping" then
    screen_color = c.black
  end

  gfx.rect_fill(m.x + 3, m.y + 4, m.w, m.h, c.dark_purple)
  gfx.rect_fill(m.x, m.y, m.w, m.h, c.dark_gray)
  gfx.rect_fill(m.x + 4, m.y + 4, m.w - 8, m.h - 8, screen_color)
  gfx.rect(m.x + 4, m.y + 4, m.w - 8, m.h - 8, c.dark_green)

  gfx.text(short_text(root.task, 9), m.x + 8, m.y + 8, c.green)
  gfx.line(m.x + 8, m.y + 19, m.x + 27, m.y + 19, c.light_gray)
  gfx.line(m.x + 8, m.y + 25, m.x + 36, m.y + 25, c.green)

  if root.ui.monitor_hover then
    gfx.rect(m.x - 2, m.y - 2, m.w + 4, m.h + 4, c.yellow)
  end

  gfx.rect_fill(m.x + 19, m.y + m.h, 10, 9, c.dark_purple)
  gfx.rect_fill(m.x + 9, m.y + m.h + 9, 30, 5, c.dark_purple)
end

function Scene.init(_root)
end

function Scene.update(_root, _dt)
end

function Scene.draw(root, dt)
  draw_floor()
  draw_table()
  draw_food_bowl(root)
  draw_monitor(root, dt)
end

return Scene
