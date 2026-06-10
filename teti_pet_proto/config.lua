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

Config.view = {
  pet_only = true,
  pet_only_bg = Config.color.dark_blue,
  pet_only_x = 160,
  pet_only_y = 144,
}

Config.scene = {
  desk_y = 126,
  floor_y = 156,
  pet = {
    x = 136,
    y = 134,
    scale = 1,
  },
  table = {
    x = 78,
    y = 134,
    w = 190,
    h = 12,
    leg_h = 24,
  },
  bowl = {
    x = 88,
    y = 121,
    w = 38,
    h = 16,
  },
  monitor = {
    x = 212,
    y = 104,
    w = 48,
    h = 36,
  },
}

Config.pet = {
  sprite_scale = 1,
  expression_speed = 5.5,
  blink_min = 2.2,
  blink_max = 4.5,
  look_min = 1.8,
  look_max = 5.0,
  low_hunger_speed = 0.62,
  critical_hunger_speed = 0.36,
  motion = {
    idle_bob_px = 2,
    idle_sway_px = 1,
    idle_shadow_squash = 2,
    working_bob_px = 1,
    working_lean_px = 2,
    sleeping_bob_px = 1,
    rate_limited_jitter_px = 1,
  },
  body = {
    outline = 5,
    shell = 10,
    shell_highlight = 16,
    shell_shadow = 5,
    shell_dark = 3,
    shell_warm = 10,
    shell_tired = 7,
    screen_frame = 5,
    screen_bezel = 10,
    screen = 5,
    screen_sleep = 5,
    screen_glow = 16,
    face = 3,
    face_dim = 5,
    face_tired = 3,
    accent = 11,
    indicator = 11,
    w = 64,
    h = 58,
    radius = 7,
    screen_w = 42,
    screen_h = 33,
    screen_radius = 3,
    side_w = 7,
    side_h = 17,
    foot_w = 9,
    foot_h = 14,
  },
}

Config.face = {
  color = 3,
  eye_dx = 8,
  eye_y_ratio = 0.36,
  mouth_y_ratio = 0.70,
  presets = {
    neutral = {
      eyes = "square",
      nose = "triplet",
      brows = {
        { x = -8, y = -11, len = 6, dy = 0 },
        { x = 8, y = -11, len = 6, dy = 0 },
      },
      look = true,
    },
    calm = {
      eyes = "closed",
      nose = "short",
      brows = {
        { x = -8, y = -12, len = 5, dy = 0 },
        { x = 8, y = -12, len = 5, dy = 0 },
      },
    },
    happy = {
      eyes = "happy",
      nose = "round",
      brows = {
        { x = -8, y = -12, len = 6, dy = -1 },
        { x = 8, y = -12, len = 6, dy = 1 },
      },
    },
    mad = {
      eyes = "square",
      nose = "bridge",
      brows = {
        { x = -8, y = -12, len = 7, dy = 2 },
        { x = 8, y = -10, len = 7, dy = -2 },
      },
    },
    curious = {
      eyes = "small",
      nose = "dot",
      brows = {
        { x = -9, y = -13, len = 6, dy = -1 },
        { x = 8, y = -11, len = 5, dy = 0 },
      },
      look = true,
    },
    worried = {
      eyes = "small",
      nose = "short",
      brows = {
        { x = -8, y = -10, len = 6, dy = 2 },
        { x = 8, y = -8, len = 6, dy = -2 },
      },
    },
    excited = {
      eyes = "highlight",
      nose = "round",
      brows = {
        { x = -8, y = -13, len = 6, dy = 0 },
        { x = 8, y = -13, len = 6, dy = 0 },
      },
    },
    sad = {
      eyes = "low",
      nose = "short",
      brows = {
        { x = -8, y = -9, len = 6, dy = 1 },
        { x = 8, y = -8, len = 6, dy = -1 },
      },
    },
    wink = {
      eyes = "wink",
      nose = "dot",
      brows = {
        { x = -8, y = -12, len = 5, dy = 0 },
        { x = 8, y = -11, len = 5, dy = -1 },
      },
      look = true,
    },
    smirk = {
      eyes = "asym",
      nose = "triplet",
      brows = {
        { x = -8, y = -11, len = 6, dy = 0 },
        { x = 8, y = -12, len = 6, dy = -1 },
      },
      look = true,
    },
    surprise = {
      eyes = "vertical",
      nose = "dot",
      brows = {
        { x = -8, y = -14, len = 4, dy = -1 },
        { x = 8, y = -14, len = 4, dy = 1 },
      },
    },
    focus = {
      eyes = "squint",
      nose = "bridge",
      brows = {
        { x = -8, y = -12, len = 7, dy = 0 },
        { x = 8, y = -12, len = 7, dy = 0 },
      },
    },
  },
  state_map = {
    idle = "idle",
    working = "focused",
    sleeping = "sleeping",
    rate_limited = "rate_limited",
    low_hunger = "sad",
  },
  aliases = {
    idle = "neutral",
    blink = "calm",
    focused = "focus",
    sleeping = "calm",
    rate_limited = "worried",
    recovered = "happy",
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
  x = 9,
  y = 10,
  w = 92,
  bar_w = 28,
  color = 8,
  dim = 7,
  bg = 2,
  corner_x = 9,
  corner_y = 164,
}

Config.log_panel = {
  max_entries = 6,
  x = 195,
  y = 42,
  w = 112,
  h = 86,
  paper = 16,
  ink = 3,
  shadow = 6,
}

return Config
