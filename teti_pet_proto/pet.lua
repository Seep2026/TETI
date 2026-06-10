local Config = require("config")
local SPRITES = require("SPRITES")
local Speech = require("speech")

local Pet = {}

local function approach(current, target, delta)
  if current < target then
    return math.min(current + delta, target)
  end
  return math.max(current - delta, target)
end

local function rect(name)
  return SPRITES.rects[name]
end

local function round(v)
  return math.floor(v + 0.5)
end

local function sprite_draw(name, x, y)
  local r = rect(name)
  if not r then
    return
  end

  local scale = Config.pet.sprite_scale or 1
  local dx = round(x)
  local dy = round(y)

  if scale == 1 then
    gfx.sspr(r.x, r.y, r.w, r.h, dx, dy)
    return
  end

  gfx.sspr_ex(
    r.x,
    r.y,
    r.w,
    r.h,
    dx,
    dy,
    round(r.w * scale),
    round(r.h * scale),
    false,
    false,
    0,
    gfx.COLOR_TRUE_WHITE,
    1
  )
end

local function sprite_draw_scaled(name, x, y, scale_x, scale_y, alpha)
  local r = rect(name)
  if not r then
    return
  end

  local base_scale = Config.pet.sprite_scale or 1
  local dx = round(x)
  local dy = round(y)
  local dw = round(r.w * base_scale * (scale_x or 1))
  local dh = round(r.h * base_scale * (scale_y or 1))
  local tint = gfx.COLOR_TRUE_WHITE or Config.color.white

  gfx.sspr_ex(r.x, r.y, r.w, r.h, dx, dy, dw, dh, false, false, 0, tint, alpha or 1)
end

local function face_from_override(root)
  if root.face_flash and root.face_flash.preset then
    return SPRITES.face_aliases[root.face_flash.preset]
  end
  if root.face_preset then
    return SPRITES.face_aliases[root.face_preset]
  end
  return nil
end

local function sprite_state(root)
  if root.main == "rate_limited" then
    return SPRITES.state_map.rate_limited
  end

  local override_face = face_from_override(root)
  if override_face then
    local body = SPRITES.state_map[root.main] and SPRITES.state_map[root.main].body or "idle_1"
    return {
      body = body,
      face = override_face,
    }
  end

  if root.main == "sleeping" then
    return SPRITES.state_map.sleeping
  end
  if root.main == "working" then
    return SPRITES.state_map.working
  end
  if root.hunger <= Config.hunger.low_threshold then
    return SPRITES.state_map.low_hunger
  end
  if root.pet.blink then
    return {
      body = SPRITES.state_map.idle.body,
      face = SPRITES.state_map.blink.face,
    }
  end

  return SPRITES.state_map.idle
end

local function pose_offset(root)
  local motion = Config.pet.motion
  local wave = math.sin(root.pet.anim * 6.28)

  if root.main == "idle" and root.hunger > Config.hunger.low_threshold then
    local x = math.floor(math.sin(root.pet.anim * 3.14) * motion.idle_sway_px + 0.5)
    local y = -math.floor((wave + 1) * 0.5 * motion.idle_bob_px + 0.5)
    return x, y
  end
  if root.main == "working" then
    local y = -math.floor((math.sin(root.pet.anim * 6.28) + 1) * 0.5 * motion.working_bob_px + 0.5)
    return motion.working_lean_px, y
  end
  if root.main == "sleeping" then
    local y = math.floor((math.sin(root.pet.anim * 6.28) + 1) * 0.5 * motion.sleeping_bob_px + 0.5)
    return 0, y
  end
  if root.main == "rate_limited" then
    local hit = math.sin(root.elapsed * 20) > 0.92
    return hit and motion.rate_limited_jitter_px or 0, 0
  end
  return 0, 0
end

local function shadow_scale(root)
  local motion = Config.pet.motion
  if root.main == "idle" and root.hunger > Config.hunger.low_threshold then
    local pulse = (math.sin(root.pet.anim * 6.28) + 1) * 0.5
    return 1 + pulse * 0.04 * motion.idle_shadow_squash, 1
  end
  if root.main == "working" then
    return 1.06, 1
  end
  if root.main == "sleeping" then
    return 0.94, 1
  end
  if root.main == "rate_limited" then
    return 1.12, 1
  end
  return 1, 1
end

local function draw_sprite_teti(root, x, baseline_y)
  local state = sprite_state(root)
  local ox, oy = pose_offset(root)
  local body_x = x + SPRITES.BODY_OFFSET_X + ox
  local body_y = baseline_y + SPRITES.BODY_OFFSET_Y + oy
  local shadow_sx, shadow_sy = shadow_scale(root)

  sprite_draw_scaled("shadow_ground", x + SPRITES.SHADOW_OFFSET_X, baseline_y + SPRITES.SHADOW_OFFSET_Y, shadow_sx, shadow_sy, 1)
  sprite_draw(state.body, body_x, body_y)
  sprite_draw("face_screen_clear", body_x + SPRITES.SCREEN_CLEAR_OFFSET_X, body_y + SPRITES.SCREEN_CLEAR_OFFSET_Y)
  sprite_draw(state.face, body_x + SPRITES.FACE_OFFSET_X, body_y + SPRITES.FACE_OFFSET_Y)
end

local function draw_sleep_marks(root, x, y)
  if root.main ~= "sleeping" then
    return
  end

  local pulse = math.sin(root.elapsed * 1.8) > -0.2
  sprite_draw(pulse and "zzz_mark_2" or "zzz_mark_1", x + 24, y - 73)
end

local function draw_rate_limited_label(root, x, y)
  if root.main ~= "rate_limited" then
    return
  end

  local c = Config.color
  local pulse = math.sin(root.elapsed * 6.28 * Config.effects.rate_limit.countdown_pulse_hz) > 0
  local text_color = pulse and c.red or c.white
  gfx.text("RESET " .. tostring(math.ceil(root.rate_limit.reset_in)) .. "s", x - 25, y - 76, text_color)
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
  if root.hunger <= Config.hunger.low_threshold or root.main == "rate_limited" then
    target_tired = 1
  end
  root.pet.tired = approach(root.pet.tired, target_tired, dt * Config.pet.expression_speed)

  root.pet.blink_timer = root.pet.blink_timer - dt
  if root.main == "idle" and root.pet.blink_timer <= 0 and not root.pet.blink then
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
  local x = Config.scene.pet.x
  local y = Config.scene.pet.y

  draw_sprite_teti(root, x, y)
  draw_sleep_marks(root, x, y)
  draw_rate_limited_label(root, x, y)
end

function Pet.draw_only(root, _dt)
  draw_sprite_teti(root, Config.view.pet_only_x, Config.view.pet_only_y)
end

function Pet.draw_speech(root, _dt)
  Speech.draw(root, Config.scene.pet.x, Config.scene.pet.y)
end

return Pet
