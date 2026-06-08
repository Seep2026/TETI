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

local function rounded_rect_fill(x, y, w, h, r, color)
  gfx.rect_fill(x + r, y, w - r * 2, h, color)
  gfx.rect_fill(x, y + r, w, h - r * 2, color)
  gfx.circ_fill(x + r, y + r, r, color)
  gfx.circ_fill(x + w - r - 1, y + r, r, color)
  gfx.circ_fill(x + r, y + h - r - 1, r, color)
  gfx.circ_fill(x + w - r - 1, y + h - r - 1, r, color)
end

local function rounded_box(x, y, w, h, r, fill, outline)
  rounded_rect_fill(x - 2, y - 2, w + 4, h + 4, r + 2, outline)
  rounded_rect_fill(x, y, w, h, r, fill)
end

local function draw_eye_pair(cx, cy, look, mode, blink, color)
  local lx = cx - 8 + look
  local rx = cx + 8 + look

  if mode == "crash" then
    gfx.line(lx - 3, cy - 3, lx + 3, cy + 3, color)
    gfx.line(lx + 3, cy - 3, lx - 3, cy + 3, color)
    gfx.line(rx - 3, cy - 3, rx + 3, cy + 3, color)
    gfx.line(rx + 3, cy - 3, rx - 3, cy + 3, color)
  elseif mode == "sleep" or blink then
    gfx.line(lx - 3, cy, lx + 3, cy, color)
    gfx.line(rx - 3, cy, rx + 3, cy, color)
  elseif mode == "focus" then
    gfx.rect_fill(lx - 3, cy - 1, 6, 2, color)
    gfx.rect_fill(rx - 3, cy - 1, 6, 2, color)
  elseif mode == "tired" then
    gfx.line(lx - 3, cy, lx + 3, cy + 1, color)
    gfx.line(rx - 3, cy + 1, rx + 3, cy, color)
  else
    gfx.rect_fill(lx - 2, cy - 3, 4, 5, color)
    gfx.rect_fill(rx - 2, cy - 3, 4, 5, color)
    gfx.px(lx - 1, cy - 2, Config.color.white)
    gfx.px(rx - 1, cy - 2, Config.color.white)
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

local function draw_mouth(cx, cy, mode, color)
  if mode == "crash" then
    gfx.line(cx - 4, cy, cx + 4, cy, color)
  elseif mode == "sleep" then
    gfx.px(cx - 1, cy, color)
    gfx.px(cx, cy + 1, color)
    gfx.px(cx + 1, cy, color)
  elseif mode == "focus" then
    gfx.line(cx - 3, cy, cx + 3, cy, color)
    gfx.px(cx + 5, cy - 1, color)
  elseif mode == "tired" then
    gfx.line(cx - 4, cy + 1, cx + 4, cy + 1, color)
  else
    gfx.line(cx - 4, cy, cx - 1, cy + 2, color)
    gfx.line(cx - 1, cy + 2, cx + 3, cy + 2, color)
    gfx.px(cx + 4, cy + 1, color)
  end
end

local function draw_legs(root, x, base_y, lean, collapsed)
  local c = Config.color
  local body = Config.pet.body
  local step = math.sin(root.pet.anim * 6.28)
  local foot_y = base_y
  local foot_h = collapsed and 3 or body.foot_h
  local offsets = { -19, -7, 7, 19 }

  for i, ox in ipairs(offsets) do
    local phase = (i % 2 == 0) and -step or step
    local fy = foot_y + (collapsed and 0 or phase * 1.2 * root.action_speed)
    local fx = x + ox + lean * 0.35
    gfx.rect_fill(fx - body.foot_w / 2, fy, body.foot_w, foot_h, body.outline)
    gfx.rect_fill(fx - body.foot_w / 2 + 1, fy + 1, body.foot_w - 2, math.max(1, foot_h - 2), body.shell_shadow)
    gfx.rect_fill(fx - body.foot_w / 2 - 1, fy + foot_h - 1, body.foot_w + 2, 2, c.dark_purple)
  end
end

local function draw_box_teti(root, x, y, mode)
  local c = Config.color
  local body = Config.pet.body
  local tired = root.pet.tired
  local work = mode == "focus"
  local sleep = mode == "sleep"
  local collapsed = mode == "crash"
  local bob = math.sin(root.pet.anim * 6.28) * 1.4 * root.action_speed
  local sway = math.sin(root.pet.anim * 6.28 + 0.9) * 1.2 * root.action_speed
  local lean = 0

  if work then
    lean = 4 + math.sin(root.elapsed * 9) * 0.8
    bob = math.sin(root.pet.anim * 12.56) * 0.8
  elseif sleep then
    bob = 5 + math.sin(root.pet.anim * 6.28) * 0.7
    sway = 0
    lean = -2
  elseif collapsed then
    local fall = clamp(root.rate_limit.age / Config.effects.rate_limit.fall_seconds, 0, 1)
    bob = 20 * fall
    sway = 0
    lean = 8 * fall
  end

  local shell_color = body.shell
  if tired > 0.65 then
    shell_color = body.shell_tired
  elseif root.time.phase == "night" then
    shell_color = body.shell_warm
  end

  local w = collapsed and 58 or body.w
  local h = collapsed and 23 or (sleep and body.h - 5 or body.h)
  local px = x - w / 2 + sway + lean * 0.25
  local py = y - h + bob
  local base_y = py + h + 1

  draw_shadow(x + sway, base_y + 9, collapsed and 62 or 54, c.dark_purple)
  draw_legs(root, x + sway, base_y, lean, collapsed)

  gfx.rect_fill(px + 4, py + h + 1, w - 8, 3, body.outline)
  rounded_box(px, py, w, h, body.radius, shell_color, body.outline)
  gfx.line(px + body.radius, py + 2, px + w - body.radius, py + 2, c.white)
  gfx.line(px + 5, py + h - 4, px + w - 6, py + h - 4, body.shell_shadow)

  local screen_w = collapsed and 40 or body.screen_w
  local screen_h = collapsed and 11 or (sleep and body.screen_h - 4 or body.screen_h)
  local sx = px + (w - screen_w) / 2 + lean * 0.35
  local sy = py + (collapsed and 7 or 10)
  local screen_color = body.screen
  if sleep then
    screen_color = body.screen_sleep
  elseif work then
    screen_color = c.dark_green
  elseif collapsed then
    screen_color = c.dark_purple
  end

  rounded_box(sx, sy, screen_w, screen_h, body.screen_radius, screen_color, body.outline)
  if work then
    gfx.rect(sx - 2, sy - 2, screen_w + 4, screen_h + 4, body.screen_glow)
  elseif root.time.phase == "night" and not collapsed then
    gfx.px(sx + screen_w - 4, sy + 3, body.face_dim)
    gfx.px(sx + screen_w - 6, sy + 4, body.face_dim)
  end

  local face_color = body.face
  if tired > 0.65 then
    face_color = body.face_tired
  elseif sleep then
    face_color = body.face_dim
  elseif collapsed then
    face_color = c.red
  end

  local face_x = sx + screen_w / 2
  local face_y = sy + screen_h / 2 - 1
  local look = (collapsed or sleep or work) and 0 or root.pet.look
  draw_eye_pair(face_x, face_y - 2, look, mode, root.pet.blink, face_color)
  draw_mouth(face_x + look * 0.4, face_y + 7, mode, face_color)

  if collapsed then
    gfx.line(px + 7, py + 6, px + 12, py + 9, c.red)
    gfx.line(px + 12, py + 9, px + 9, py + 12, c.red)
  else
    local light_on = math.sin(root.elapsed * (work and 12 or 3)) > -0.2
    gfx.rect_fill(px + w - 10, py + 6, 4, 4, body.outline)
    gfx.rect_fill(px + w - 9, py + 7, 2, 2, light_on and body.indicator or body.shell_shadow)
    gfx.line(px + 7, py + 8, px + 12, py + 8, body.shell_shadow)
    gfx.line(px + 7, py + 12, px + 13, py + 12, body.shell_shadow)
  end

  if work then
    gfx.text("..", px + w + 4, py + 13, body.screen_glow)
  end
end

local function draw_sleep_marks(root, x, y)
  local c = Config.color
  gfx.text("z", x + 26, y - 47, c.white)
  gfx.text("z", x + 35, y - 58, c.light_gray)
  gfx.circ(x + 20, y - 34, 4 + math.sin(root.elapsed * 1.8), c.light_gray)
end

local function draw_rate_limited(root, x, y)
  local c = Config.color
  draw_box_teti(root, x, y, "crash")
  local pulse = math.sin(root.elapsed * 6.28 * Config.effects.rate_limit.countdown_pulse_hz) > 0
  local text_color = pulse and c.red or c.white
  gfx.text("RESET " .. tostring(math.ceil(root.rate_limit.reset_in)) .. "s", x - 25, y - 44, text_color)
end

function Pet.init(root)
  Speech.init(root)
  root.pet.anim = 0
  root.pet.blink_timer = Config.pet.blink_min
  root.pet.blink = false
  root.pet.blink_age = 0
  root.pet.tired = 0
  root.pet.look = 0
  root.pet.look_target = 0
  root.pet.look_timer = Config.pet.look_min
end

function Pet.update(root, dt)
  root.pet.anim = root.pet.anim or 0
  root.pet.blink_timer = root.pet.blink_timer or Config.pet.blink_min
  root.pet.blink_age = root.pet.blink_age or 0
  root.pet.tired = root.pet.tired or 0
  root.pet.look = root.pet.look or 0
  root.pet.look_target = root.pet.look_target or 0
  root.pet.look_timer = root.pet.look_timer or Config.pet.look_min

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

  root.pet.look_timer = root.pet.look_timer - dt
  if root.pet.look_timer <= 0 then
    local choices = { -2, 0, 2 }
    root.pet.look_target = choices[math.random(1, #choices)]
    root.pet.look_timer = Config.pet.look_min + math.random() * (Config.pet.look_max - Config.pet.look_min)
  end
  root.pet.look = approach(root.pet.look, root.pet.look_target, dt * Config.pet.expression_speed)

  Speech.update(root, dt)
end

function Pet.draw(root, _dt)
  draw_food_bowl(root)

  local x = Config.scene.pet.x
  local y = Config.scene.pet.y

  if root.main == "sleeping" then
    draw_box_teti(root, x, y, "sleep")
    draw_sleep_marks(root, x, y)
  elseif root.main == "rate_limited" then
    draw_rate_limited(root, x, y)
  elseif root.main == "working" then
    draw_box_teti(root, x, y, "focus")
  else
    local mode = root.hunger <= Config.hunger.low_threshold and "tired" or "idle"
    draw_box_teti(root, x, y, mode)
  end
end

function Pet.draw_speech(root, _dt)
  Speech.draw(root, Config.scene.pet.x, Config.scene.pet.y)
end

return Pet
