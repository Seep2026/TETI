local Config = require("config")

local State = {}

local VALID_STATE = {
  idle = true,
  working = true,
  sleeping = true,
  rate_limited = true,
}

local VALID_PHASE = {
  dawn = true,
  day = true,
  dusk = true,
  night = true,
}

local VALID_WEATHER = {
  sun = true,
  rain = true,
  snow = true,
  storm = true,
}

local MACHINE = {
  idle = {
    on_enter = function(root)
      root.pet.pose = "stand"
    end,
    update = function(_root, _dt)
    end,
  },
  working = {
    on_enter = function(root)
      root.pet.pose = "work"
    end,
    update = function(root, _dt)
      root.pet.work_tick = root.pet.work_tick + 1
    end,
  },
  sleeping = {
    on_enter = function(root)
      root.pet.pose = "sleep"
    end,
    update = function(_root, _dt)
    end,
  },
  rate_limited = {
    on_enter = function(root)
      root.pet.pose = "crashed"
      root.rate_limit.age = 0
    end,
    update = function(root, dt)
      root.rate_limit.age = root.rate_limit.age + dt
    end,
  },
}

State.machine = MACHINE

local function clamp(v, lo, hi)
  if v < lo then
    return lo
  end
  if v > hi then
    return hi
  end
  return v
end

local function as_number(value, fallback)
  local n = tonumber(value)
  if n == nil then
    return fallback
  end
  return n
end

local function normalize_state(value, fallback)
  if type(value) == "string" and VALID_STATE[value] then
    return value
  end
  return fallback or Config.state.default_state
end

local function normalize_phase(value, fallback)
  if type(value) == "string" and VALID_PHASE[value] then
    return value
  end
  return fallback or "day"
end

local function normalize_weather(value, fallback)
  if type(value) == "string" and VALID_WEATHER[value] then
    return value
  end
  return fallback or "sun"
end

local function valid_face(value)
  if type(value) ~= "string" then
    return false
  end
  return Config.face.presets[value] ~= nil or Config.face.aliases[value] ~= nil
end

local function emit(root, name, payload)
  payload = payload or {}
  payload.name = name
  payload.at = root.elapsed
  table.insert(root.events, payload)
end

function State.new()
  local root = {
    elapsed = 0,
    main = Config.state.default_state,
    previous = nil,
    fallback_state = Config.state.default_state,
    state_time = 0,
    action_speed = 1,
    events = {},
    task = "waiting for signal",
    tokens = {
      used = 0,
      limit = 0,
    },
    time = {
      phase = "day",
    },
    weather = {
      kind = "sun",
      temp_c = 22,
      particles = {},
      current_kind = nil,
      lightning_timer = 3,
      lightning_flash = 0,
    },
    hunger = Config.hunger.initial,
    face_preset = nil,
    face_flash = nil,
    rate_limit = {
      active = false,
      reset_in = 0,
      age = 0,
    },
    pet = {
      pose = "stand",
      anim = 0,
      blink_timer = 2,
      blink = false,
      blink_age = 0,
      tired = 0,
      work_tick = 0,
    },
    speech = {
      text = "",
      visible = 0,
      char_accum = 0,
      active = false,
      hold = 0,
      next_at = 1.0,
      bleep_timer = 0,
    },
    effects = {
      confetti = {},
    },
    logs = {
      entries = {},
      updated_at = 0,
    },
    ui = {
      log_open = false,
    },
    bridge = {
      poll_timer = 0,
      last_poll = 0,
      last_status_ok = false,
      last_history_ok = false,
      status_error = nil,
      history_error = nil,
    },
  }

  MACHINE[root.main].on_enter(root)
  return root
end

function State.set_main_state(root, state_name, reason)
  state_name = normalize_state(state_name, Config.state.default_state)

  if root.main == state_name then
    return false
  end

  local from = root.main
  root.previous = from
  root.main = state_name
  root.state_time = 0

  if from == "rate_limited" and state_name ~= "rate_limited" then
    root.face_flash = {
      preset = "recovered",
      until_time = root.elapsed + 2.0,
    }
    emit(root, "rate_limit_recovered", {
      from = from,
      to = state_name,
      reason = reason or "unknown",
    })
  end

  emit(root, "state_changed", {
    from = from,
    to = state_name,
    reason = reason or "unknown",
  })

  local def = MACHINE[state_name]
  if def and def.on_enter then
    def.on_enter(root, from)
  end

  return true
end

function State.action_speed_for(root)
  local hunger = root.hunger
  if hunger <= Config.hunger.critical_threshold then
    return Config.pet.critical_hunger_speed
  end
  if hunger <= Config.hunger.low_threshold then
    return Config.pet.low_hunger_speed
  end
  return 1
end

function State.apply_status(root, status)
  if type(status) ~= "table" then
    return
  end

  root.task = tostring(status.task or root.task)

  if type(status.tokens) == "table" then
    root.tokens.used = as_number(status.tokens.used, root.tokens.used)
    root.tokens.limit = as_number(status.tokens.limit, root.tokens.limit)
  elseif status.tokens ~= nil then
    root.tokens.used = as_number(status.tokens, root.tokens.used)
  end

  if type(status.time) == "table" then
    root.time.phase = normalize_phase(status.time.phase, root.time.phase)
  end

  if type(status.weather) == "table" then
    root.weather.kind = normalize_weather(status.weather.kind, root.weather.kind)
    root.weather.temp_c = as_number(status.weather.temp_c, root.weather.temp_c)
  end

  if status.hunger ~= nil then
    root.hunger = clamp(as_number(status.hunger, root.hunger), 0, Config.hunger.max)
  end

  root.face_preset = nil
  if valid_face(status.face) then
    root.face_preset = status.face
  end

  local desired = normalize_state(status.state, root.fallback_state)
  if desired ~= "rate_limited" then
    root.fallback_state = desired
  end

  if type(status.rate_limit) == "table" then
    root.rate_limit.active = status.rate_limit.active == true
    root.rate_limit.reset_in = clamp(as_number(status.rate_limit.reset_in, root.rate_limit.reset_in), 0, 9999)
  else
    root.rate_limit.active = desired == "rate_limited"
  end

  if root.rate_limit.active or desired == "rate_limited" then
    desired = "rate_limited"
  end

  State.set_main_state(root, desired, "bridge")
end

function State.apply_history(root, history)
  if type(history) ~= "table" then
    return
  end

  local source = history.entries or history.activities or history
  if type(source) ~= "table" then
    return
  end

  local entries = {}
  local max_entries = Config.log_panel.max_entries

  for i = 1, #source do
    local item = source[i]
    if type(item) == "table" then
      entries[#entries + 1] = {
        time = tostring(item.time or item.at or ""),
        kind = tostring(item.kind or "note"),
        text = tostring(item.text or item.message or item.task or ""),
      }
    else
      entries[#entries + 1] = {
        time = "",
        kind = "note",
        text = tostring(item),
      }
    end

    if #entries >= max_entries then
      break
    end
  end

  root.logs.entries = entries
  root.logs.updated_at = root.elapsed
end

function State.update(root, dt)
  root.elapsed = root.elapsed + dt
  root.state_time = root.state_time + dt

  if root.face_flash and root.elapsed >= root.face_flash.until_time then
    root.face_flash = nil
  end

  root.hunger = clamp(root.hunger - Config.hunger.decay_per_sec * dt, 0, Config.hunger.max)
  root.action_speed = State.action_speed_for(root)

  if root.rate_limit.active then
    root.rate_limit.reset_in = clamp(root.rate_limit.reset_in - dt, 0, 9999)
    if root.rate_limit.reset_in <= 0 then
      root.rate_limit.active = false
      State.set_main_state(root, root.fallback_state, "rate_limit_timer")
    end
  end

  local def = MACHINE[root.main]
  if def and def.update then
    def.update(root, dt)
  end
end

function State.clear_events(root)
  root.events = {}
end

return State
