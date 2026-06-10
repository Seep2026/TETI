local Config = require("config")

local Face = {}

local function floor(v)
  return math.floor(v + 0.5)
end

local function color()
  return Config.pet.body.face
end

local function draw_brows(cx, eye_y, preset, ink)
  if not preset.brows then
    return
  end

  for _, brow in ipairs(preset.brows) do
    local len = brow.len or 5
    local x1 = floor(cx + brow.x - len / 2)
    local y1 = floor(eye_y + brow.y)
    local x2 = floor(cx + brow.x + len / 2)
    local y2 = floor(y1 + (brow.dy or 0))
    gfx.line(x1, y1, x2, y2, ink)
  end
end

local function draw_square_eye(x, y, w, h, ink)
  gfx.rect_fill(floor(x - w / 2), floor(y - h / 2), w, h, ink)
end

local function draw_eye_pair(cx, cy, kind, look, blink, ink)
  local dx = Config.face.eye_dx
  local lx = cx - dx + look
  local rx = cx + dx + look

  if blink then
    kind = "closed"
  end

  if kind == "closed" then
    gfx.line(lx - 4, cy, lx + 4, cy, ink)
    gfx.line(rx - 4, cy, rx + 4, cy, ink)
  elseif kind == "happy" then
    gfx.line(lx - 4, cy + 1, lx, cy + 3, ink)
    gfx.line(lx, cy + 3, lx + 4, cy + 1, ink)
    gfx.line(rx - 4, cy + 1, rx, cy + 3, ink)
    gfx.line(rx, cy + 3, rx + 4, cy + 1, ink)
  elseif kind == "squint" then
    gfx.rect_fill(lx - 4, cy - 1, 8, 2, ink)
    gfx.rect_fill(rx - 4, cy - 1, 8, 2, ink)
  elseif kind == "low" then
    gfx.rect_fill(lx - 3, cy + 1, 6, 2, ink)
    gfx.rect_fill(rx - 3, cy + 1, 6, 2, ink)
  elseif kind == "small" then
    draw_square_eye(lx, cy, 3, 4, ink)
    draw_square_eye(rx, cy, 3, 4, ink)
  elseif kind == "asym" then
    draw_square_eye(lx, cy + 1, 3, 3, ink)
    draw_square_eye(rx, cy - 1, 5, 5, ink)
  elseif kind == "wink" then
    gfx.line(lx - 4, cy, lx + 4, cy, ink)
    draw_square_eye(rx, cy, 4, 5, ink)
  elseif kind == "highlight" then
    draw_square_eye(lx, cy, 5, 5, ink)
    draw_square_eye(rx, cy, 5, 5, ink)
    gfx.px(lx - 1, cy - 1, Config.color.white)
    gfx.px(rx - 1, cy - 1, Config.color.white)
  elseif kind == "vertical" then
    draw_square_eye(lx, cy, 3, 8, ink)
    draw_square_eye(rx, cy, 3, 8, ink)
  else
    draw_square_eye(lx, cy, 4, 5, ink)
    draw_square_eye(rx, cy, 4, 5, ink)
  end
end

local function draw_nose_mouth(cx, y, kind, ink)
  if kind == "short" then
    gfx.rect_fill(cx - 5, y + 1, 4, 3, ink)
    gfx.rect_fill(cx + 2, y + 1, 5, 3, ink)
  elseif kind == "round" then
    gfx.circ_fill(cx - 5, y + 2, 2, ink)
    gfx.rect_fill(cx - 1, y + 1, 5, 3, ink)
    gfx.circ_fill(cx + 7, y + 2, 2, ink)
  elseif kind == "dot" then
    gfx.rect_fill(cx - 2, y + 1, 3, 3, ink)
    gfx.px(cx + 4, y + 2, ink)
  elseif kind == "bridge" then
    gfx.rect_fill(cx - 1, y - 4, 3, 8, ink)
    gfx.rect_fill(cx - 8, y + 1, 4, 4, ink)
    gfx.rect_fill(cx + 6, y + 1, 4, 4, ink)
  else
    gfx.rect_fill(cx - 9, y - 1, 4, 5, ink)
    gfx.rect_fill(cx - 2, y, 7, 3, ink)
    gfx.rect_fill(cx + 8, y - 1, 4, 5, ink)
  end
end

function Face.exists(name)
  if type(name) ~= "string" then
    return false
  end
  return Config.face.presets[name] ~= nil or Config.face.aliases[name] ~= nil
end

function Face.preset_name(name)
  if Config.face.presets[name] then
    return name
  end
  return Config.face.aliases[name] or "neutral"
end

function Face.resolve(root, mode)
  if Face.exists(root.face_preset) then
    return root.face_preset
  end
  if root.face_flash and Face.exists(root.face_flash.preset) then
    return root.face_flash.preset
  end
  if root.hunger <= Config.hunger.low_threshold then
    return Config.face.state_map.low_hunger
  end
  if mode == "crash" then
    return Config.face.state_map.rate_limited
  end
  if mode == "sleep" then
    return Config.face.state_map.sleeping
  end
  if mode == "focus" then
    return Config.face.state_map.working
  end
  return Config.face.state_map.idle
end

function Face.draw(root, screen, preset_name)
  local preset = Config.face.presets[Face.preset_name(preset_name)] or Config.face.presets.neutral
  local ink = color()
  local look = 0
  local blink = root.pet.blink

  if preset.look then
    look = root.pet.look or 0
  else
    blink = false
  end

  local cx = floor(screen.x + screen.w / 2)
  local eye_y = floor(screen.y + screen.h * Config.face.eye_y_ratio)
  local mouth_y = floor(screen.y + screen.h * Config.face.mouth_y_ratio)

  draw_brows(cx, eye_y, preset, ink)
  draw_eye_pair(cx, eye_y, preset.eyes, look, blink, ink)
  draw_nose_mouth(cx + floor(look * 0.35), mouth_y, preset.nose, ink)
end

return Face
