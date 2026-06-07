local Config = require("config")
local Speech = require("speech")

local Pet = {}

local function clamp(v, lo, hi)
  if v < lo then
    return lo
  end
  if v > hi then
    return hi
  end
  return v
end

local function approach(current, target, delta)
  if current < target then
    return math.min(current + delta, target)
  end
  return math.max(current - delta, target)
end

local function draw_eye(x, y, tired, blink, color)
  if blink then
    gfx.line(x - 2, y, x + 2, y, color)
  elseif tired > 0.6 then
    gfx.line(x - 2, y, x + 2, y + 1, color)
  else
    gfx.rect_fill(x - 1, y - 1, 2, 3, color)
  end
end

local function draw_shadow(x, y, w, color)
  gfx.rect_fill(x - w / 2, y, w, 3, color)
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

  gfx.rect_fill(bowl.x + 2, bowl.y + 2, bowl.w, bowl.h, c.dark_gray)
  gfx.tri_fill(bowl.x, bowl.y + 3, bowl.x + bowl.w, bowl.y + 3, bowl.x + bowl.w - 5, bowl.y + bowl.h, c.light_gray)
  gfx.tri_fill(bowl.x, bowl.y + 3, bowl.x + 5, bowl.y + bowl.h, bowl.x + bowl.w - 5, bowl.y + bowl.h, c.light_gray)
  gfx.rect(bowl.x, bowl.y + 3, bowl.w, bowl.h - 3, c.dark_purple)

  if fill_h > 0 then
    gfx.rect_fill(bowl.x + 6, fill_y, bowl.w - 12, fill_h, fill_color)
    gfx.line(bowl.x + 6, fill_y, bowl.x + bowl.w - 7, fill_y, c.white)
  end

  gfx.text("FOOD", bowl.x + 7, bowl.y + 4, c.dark_purple)
end

local function draw_idle_or_working(root, x, y)
  local c = Config.color
  local body = Config.pet.body
  local bob = math.sin(root.pet.anim * 6.28) * 2 * root.action_speed
  local work = root.main == "working"
  local tired = root.pet.tired
  local fill = tired > 0.65 and body.fill_tired or body.fill

  if work then
    bob = math.sin(root.pet.anim * 12.56) * 1.2
  end

  local py = y + bob
  draw_shadow(x, y + 19, 38, c.dark_purple)

  gfx.circ_fill(x, py, 17, body.outline)
  gfx.circ_fill(x, py, 15, fill)
  gfx.circ_fill(x - 10, py - 15, 6, body.outline)
  gfx.circ_fill(x + 10, py - 15, 6, body.outline)
  gfx.circ_fill(x - 10, py - 15, 4, fill)
  gfx.circ_fill(x + 10, py - 15, 4, fill)

  gfx.rect_fill(x - 11, py + 11, 8, 8, body.outline)
  gfx.rect_fill(x + 3, py + 11, 8, 8, body.outline)
  gfx.rect_fill(x - 9, py + 11, 4, 6, fill)
  gfx.rect_fill(x + 5, py + 11, 4, 6, fill)

  local blink = root.pet.blink
  draw_eye(x - 6, py - 4 + tired * 2, tired, blink, body.outline)
  draw_eye(x + 6, py - 4 + tired * 2, tired, blink, body.outline)

  if root.main == "working" then
    local paw_y = py + 7 + math.sin(root.elapsed * 18) * 2
    gfx.line(x - 8, py + 6, x - 21, paw_y, body.outline)
    gfx.line(x + 8, py + 6, x + 20, py + 9 - math.sin(root.elapsed * 16) * 2, body.outline)
    gfx.rect_fill(x - 34, y + 20, 28, 5, c.light_gray)
    gfx.line(x - 30, y + 22, x - 11, y + 22, c.dark_purple)
  else
    gfx.rect_fill(x - 2, py + 4, 4, 2, body.blush)
  end

  if tired > 0.65 then
    gfx.line(x - 4, py + 6, x + 4, py + 6, body.outline)
  else
    gfx.px(x, py + 6, body.outline)
  end

  gfx.rect_fill(x - 8, py + 15, 16, 3, body.accent)
end

local function draw_sleeping(root, x, y)
  local c = Config.color
  local body = Config.pet.body
  local breathe = math.sin(root.pet.anim * 6.28) * 1.5
  local py = y + 8 + breathe

  draw_shadow(x, y + 21, 42, c.dark_purple)
  gfx.circ_fill(x, py, 18, body.outline)
  gfx.circ_fill(x, py, 16, body.fill)
  gfx.circ_fill(x - 11, py - 12, 6, body.outline)
  gfx.circ_fill(x - 11, py - 12, 4, body.fill)
  gfx.line(x - 7, py - 3, x - 1, py - 3, body.outline)
  gfx.line(x + 5, py - 3, x + 11, py - 3, body.outline)
  gfx.text("z", x + 22, py - 24, c.white)
  gfx.text("z", x + 30, py - 34, c.light_gray)
end

local function draw_rate_limited(root, x, y)
  local c = Config.color
  local body = Config.pet.body
  local fall = clamp(root.rate_limit.age / Config.effects.rate_limit.fall_seconds, 0, 1)
  local squash = 1 + fall * 0.35
  local py = y + 15 * fall

  draw_shadow(x, y + 24, 48, c.dark_purple)
  gfx.rect_fill(x - 22 * squash, py + 5, 44 * squash, 13, body.outline)
  gfx.circ_fill(x - 21 * squash, py + 11, 7, body.outline)
  gfx.circ_fill(x + 21 * squash, py + 11, 7, body.outline)
  gfx.rect_fill(x - 19 * squash, py + 7, 38 * squash, 9, body.fill_tired)
  gfx.circ_fill(x - 18 * squash, py + 11, 5, body.fill_tired)
  gfx.circ_fill(x + 18 * squash, py + 11, 5, body.fill_tired)

  gfx.line(x - 8, py + 8, x - 4, py + 12, body.outline)
  gfx.line(x - 4, py + 8, x - 8, py + 12, body.outline)
  gfx.line(x + 4, py + 8, x + 8, py + 12, body.outline)
  gfx.line(x + 8, py + 8, x + 4, py + 12, body.outline)
  gfx.line(x - 5, py + 16, x + 5, py + 16, body.outline)

  local pulse = math.sin(root.elapsed * 6.28 * Config.effects.rate_limit.countdown_pulse_hz) > 0
  local text_color = pulse and c.red or c.white
  gfx.text("RESET " .. tostring(math.ceil(root.rate_limit.reset_in)) .. "s", x - 25, py - 16, text_color)
end

function Pet.init(root)
  Speech.init(root)
  root.pet.anim = 0
  root.pet.blink_timer = Config.pet.blink_min
  root.pet.blink = false
  root.pet.blink_age = 0
  root.pet.tired = 0
end

function Pet.update(root, dt)
  local state_def = Config.state.states[root.main] or Config.state.states.idle
  root.pet.anim = root.pet.anim + dt * state_def.anim_hz * root.action_speed

  local target_tired = 0
  if root.hunger <= Config.hunger.low_threshold then
    target_tired = 1
  end
  if root.main == "rate_limited" then
    target_tired = 1
  end
  root.pet.tired = approach(root.pet.tired, target_tired, dt * Config.pet.expression_speed)

  root.pet.blink_timer = root.pet.blink_timer - dt
  if root.pet.blink_timer <= 0 and not root.pet.blink then
    root.pet.blink = true
    root.pet.blink_age = 0.12
  end
  if root.pet.blink then
    root.pet.blink_age = root.pet.blink_age - dt
    if root.pet.blink_age <= 0 then
      root.pet.blink = false
      root.pet.blink_timer = Config.pet.blink_min + math.random() * (Config.pet.blink_max - Config.pet.blink_min)
    end
  end

  Speech.update(root, dt)
end

function Pet.draw(root, _dt)
  draw_food_bowl(root)

  local x = Config.scene.pet.x
  local y = Config.scene.pet.y

  if root.main == "sleeping" then
    draw_sleeping(root, x, y)
  elseif root.main == "rate_limited" then
    draw_rate_limited(root, x, y)
  else
    draw_idle_or_working(root, x, y)
  end
end

function Pet.draw_speech(root, _dt)
  Speech.draw(root, Config.scene.pet.x, Config.scene.pet.y)
end

return Pet
