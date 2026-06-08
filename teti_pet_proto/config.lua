local Config = {}

local function color(name, fallback)
  if gfx and gfx[name] then
    return gfx[name]
  end
  return fallback
end

Config.screen = {
  w = 320,
  h = 180,
}

Config.color = {
  black = color("COLOR_BLACK", 1),
  dark_blue = color("COLOR_DARK_BLUE", 2),
  dark_purple = color("COLOR_DARK_PURPLE", 3),
  dark_green = color("COLOR_DARK_GREEN", 4),
  brown = color("COLOR_BROWN", 5),
  dark_gray = color("COLOR_DARK_GRAY", 6),
  light_gray = color("COLOR_LIGHT_GRAY", 7),
  white = color("COLOR_WHITE", 8),
  red = color("COLOR_RED", 9),
  orange = color("COLOR_ORANGE", 10),
  yellow = color("COLOR_YELLOW", 11),
  green = color("COLOR_GREEN", 12),
  blue = color("COLOR_BLUE", 13),
  indigo = color("COLOR_INDIGO", 14),
  pink = color("COLOR_PINK", 15),
  peach = color("COLOR_PEACH", 16),
}

Config.bridge = {
  poll_interval = 0.5,
  status_path = "status.json",
  history_path = "history.json",
}

Config.scene = {
  desk_y = 126,
  floor_y = 156,
  pet = {
    x = 136,
    y = 116,
    scale = 1,
  },
  bowl = {
    x = 64,
    y = 135,
    w = 38,
    h = 16,
  },
  monitor = {
    x = 216,
    y = 82,
    w = 48,
    h = 36,
  },
}

Config.pet = {
  expression_speed = 5.5,
  blink_min = 2.2,
  blink_max = 4.5,
  look_min = 1.8,
  look_max = 5.0,
  low_hunger_speed = 0.62,
  critical_hunger_speed = 0.36,
  body = {
    outline = 3,
    shell = 7,
    shell_shadow = 6,
    shell_warm = 16,
    shell_tired = 5,
    screen = 2,
    screen_sleep = 1,
    screen_glow = 12,
    face = 11,
    face_dim = 7,
    face_tired = 10,
    accent = 12,
    indicator = 15,
    w = 50,
    h = 42,
    radius = 6,
    screen_w = 34,
    screen_h = 22,
    screen_radius = 4,
    foot_w = 8,
    foot_h = 8,
  },
}

Config.state = {
  default_state = "idle",
  states = {
    idle = {
      anim_hz = 1.3,
      speech_min = 4.5,
      speech_max = 9.0,
    },
    working = {
      anim_hz = 3.4,
      speech_min = 3.2,
      speech_max = 6.0,
    },
    sleeping = {
      anim_hz = 0.55,
      speech_min = 7.0,
      speech_max = 12.0,
    },
    rate_limited = {
      anim_hz = 5.5,
      speech_min = 2.5,
      speech_max = 4.5,
    },
  },
}

Config.hunger = {
  initial = 86,
  max = 100,
  decay_per_sec = 0.28,
  low_threshold = 34,
  critical_threshold = 14,
}

Config.sky = {
  cloud_speed = 3.0,
  desk_glow = {
    x = 86,
    y = 104,
    w = 118,
    h = 22,
    warm = 10,
    hot = 16,
  },
  phases = {
    dawn = {
      top = 14,
      mid = 15,
      horizon = 16,
      light = 10,
      celestial = "sunrise",
      star_count = 0,
    },
    day = {
      top = 13,
      mid = 13,
      horizon = 7,
      light = 11,
      celestial = "sun",
      star_count = 0,
    },
    dusk = {
      top = 3,
      mid = 14,
      horizon = 10,
      light = 15,
      celestial = "sunset",
      star_count = 5,
    },
    night = {
      top = 1,
      mid = 2,
      horizon = 3,
      light = 7,
      celestial = "moon",
      star_count = 18,
    },
  },
}

Config.weather = {
  particle_count = {
    sun = 12,
    rain = 72,
    snow = 46,
    storm = 96,
  },
  wind = {
    sun = 2,
    rain = -16,
    snow = -6,
    storm = -28,
  },
  speed = {
    sun = 8,
    rain = 150,
    snow = 28,
    storm = 190,
  },
  storm = {
    lightning_min = 2.8,
    lightning_max = 6.5,
    flash_seconds = 0.08,
  },
}

Config.speech = {
  chars_per_sec = 18,
  bleep_min_interval = 0.045,
  bleep_sound = "bleep",
  bleep_volume = 0.22,
  hold_seconds = 2.4,
  max_chars_per_line = 23,
  lines = {
    idle = {
      "soft standby hum.",
      "i am keeping watch.",
      "desk weather: soft.",
      "tap the little screen?",
    },
    working = {
      "processing quietly.",
      "build sparks detected.",
      "i can hear the tokens.",
      "screen focus mode.",
    },
    sleeping = {
      "zzz... cached dreams...",
      "wake me when it compiles.",
      "low power glow.",
    },
    rate_limited = {
      "bonk. ceiling reached.",
      "too many sparks...",
      "system nap enforced.",
      "counting crumbs of time.",
    },
    low_hunger = {
      "snack queue is empty...",
      "my bowl is looking thin.",
      "battery feels snack-shaped.",
    },
    after_recovery = {
      "and we are back!",
      "sparkles restored.",
      "standing up again.",
    },
  },
}

Config.effects = {
  rate_limit = {
    fall_seconds = 0.32,
    countdown_pulse_hz = 4.0,
    crash_star_count = 5,
    crash_star_radius = 22,
  },
  confetti = {
    count = 54,
    gravity = 72,
    min_vx = -44,
    max_vx = 44,
    min_vy = -118,
    max_vy = -52,
    ttl = 2.2,
  },
}

Config.hud = {
  x = 8,
  y = 8,
  w = 112,
  bar_w = 42,
  color = 8,
  dim = 7,
  bg = 2,
}

Config.log_panel = {
  max_entries = 6,
  x = 198,
  y = 28,
  w = 112,
  h = 86,
  paper = 16,
  ink = 3,
  shadow = 6,
}

return Config
