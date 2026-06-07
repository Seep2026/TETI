local Config = require("config")

local Speech = {}

local function rand_range(min_value, max_value)
  return min_value + math.random() * (max_value - min_value)
end

local function state_delay(state_name)
  local def = Config.state.states[state_name] or Config.state.states.idle
  return rand_range(def.speech_min, def.speech_max)
end

local function line_for(context)
  local pool = Config.speech.lines[context] or Config.speech.lines.idle
  return pool[math.random(1, #pool)]
end

local function play_bleep(root)
  if root.speech.bleep_timer > 0 then
    return
  end

  root.speech.bleep_timer = Config.speech.bleep_min_interval

  if sfx and sfx.play_ex then
    local pitch = 0.92 + math.random() * 0.18
    pcall(sfx.play_ex, Config.speech.bleep_sound, Config.speech.bleep_volume, pitch, 0)
  end
end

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

function Speech.init(root)
  root.speech.active = false
  root.speech.text = ""
  root.speech.visible = 0
  root.speech.char_accum = 0
  root.speech.hold = 0
  root.speech.next_at = root.elapsed + 1.0
  root.speech.bleep_timer = 0
end

function Speech.say(root, text)
  root.speech.text = text
  root.speech.visible = 0
  root.speech.char_accum = 0
  root.speech.hold = Config.speech.hold_seconds
  root.speech.active = true
  root.speech.bleep_timer = 0
end

function Speech.say_random(root, context)
  Speech.say(root, line_for(context))
end

local function event_speech(root)
  for _, event in ipairs(root.events) do
    if event.name == "rate_limit_recovered" then
      Speech.say_random(root, "after_recovery")
      root.speech.next_at = root.elapsed + state_delay(root.main)
      return
    end

    if event.name == "state_changed" then
      if event.to == "rate_limited" then
        Speech.say_random(root, "rate_limited")
      elseif event.to == "working" then
        Speech.say_random(root, "working")
      elseif event.to == "sleeping" then
        Speech.say_random(root, "sleeping")
      else
        Speech.say_random(root, "idle")
      end
      root.speech.next_at = root.elapsed + state_delay(event.to)
      return
    end
  end
end

function Speech.update(root, dt)
  event_speech(root)

  if root.speech.bleep_timer > 0 then
    root.speech.bleep_timer = root.speech.bleep_timer - dt
  end

  if root.speech.active then
    local total = #root.speech.text
    if root.speech.visible < total then
      root.speech.char_accum = root.speech.char_accum + dt * Config.speech.chars_per_sec
      while root.speech.char_accum >= 1 and root.speech.visible < total do
        root.speech.visible = root.speech.visible + 1
        root.speech.char_accum = root.speech.char_accum - 1
        local char = string.sub(root.speech.text, root.speech.visible, root.speech.visible)
        if char ~= " " and char ~= "." then
          play_bleep(root)
        end
      end
    else
      root.speech.hold = root.speech.hold - dt
      if root.speech.hold <= 0 then
        root.speech.active = false
        root.speech.next_at = root.elapsed + state_delay(root.main)
      end
    end

    return
  end

  if root.elapsed >= root.speech.next_at then
    local context = root.main
    if root.hunger <= Config.hunger.low_threshold and root.main ~= "rate_limited" then
      context = "low_hunger"
    end
    Speech.say_random(root, context)
  end
end

function Speech.draw(root, anchor_x, anchor_y)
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
  local y = anchor_y - h - 40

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

return Speech
