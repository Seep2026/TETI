local SPRITES = {}

SPRITES.ATLAS_W = 256
SPRITES.ATLAS_H = 192

SPRITES.CELL_64 = 64
SPRITES.CELL_32 = 32

SPRITES.BODY_ANCHOR_X = 32
SPRITES.BODY_BASELINE_Y = 58
SPRITES.BODY_OFFSET_X = -32
SPRITES.BODY_OFFSET_Y = -58

SPRITES.FACE_OFFSET_X = 16
SPRITES.FACE_OFFSET_Y = 12
SPRITES.FACE_CENTER_X = 16
SPRITES.FACE_CENTER_Y = 16
SPRITES.FACE_EYE_AXIS_Y = 12
SPRITES.FACE_MOUTH_AXIS_Y = 22
SPRITES.SCREEN_CLEAR_OFFSET_X = SPRITES.FACE_OFFSET_X
SPRITES.SCREEN_CLEAR_OFFSET_Y = SPRITES.FACE_OFFSET_Y

SPRITES.SHADOW_OFFSET_X = -32
SPRITES.SHADOW_OFFSET_Y = -14

SPRITES.rects = {
  body_front_3q = { x = 0, y = 0, w = 64, h = 64 },
  body_top = { x = 64, y = 0, w = 64, h = 64 },
  body_side = { x = 128, y = 0, w = 64, h = 64 },
  shadow_ground = { x = 192, y = 0, w = 64, h = 32 },

  face_neutral = { x = 0, y = 64, w = 32, h = 32 },
  face_blink = { x = 32, y = 64, w = 32, h = 32 },
  face_sleepy = { x = 64, y = 64, w = 32, h = 32 },
  face_focused = { x = 96, y = 64, w = 32, h = 32 },
  face_rate_limited = { x = 128, y = 64, w = 32, h = 32 },
  face_happy = { x = 160, y = 64, w = 32, h = 32 },
  face_surprised = { x = 192, y = 64, w = 32, h = 32 },
  face_low_energy = { x = 224, y = 64, w = 32, h = 32 },

  bubble_tail_small = { x = 0, y = 96, w = 32, h = 32 },
  zzz_mark_1 = { x = 32, y = 96, w = 32, h = 32 },
  zzz_mark_2 = { x = 64, y = 96, w = 32, h = 32 },
  crash_star_1 = { x = 96, y = 96, w = 32, h = 32 },
  crash_star_2 = { x = 128, y = 96, w = 32, h = 32 },
  sparkle_1 = { x = 160, y = 96, w = 32, h = 32 },
  confetti_1 = { x = 192, y = 96, w = 32, h = 32 },
  face_screen_clear = { x = 224, y = 96, w = 32, h = 32 },

  idle_1 = { x = 0, y = 128, w = 64, h = 64 },
  sleep_droop = { x = 64, y = 128, w = 64, h = 64 },
  rate_limited_slump = { x = 128, y = 128, w = 64, h = 64 },
  working_lean_1 = { x = 192, y = 128, w = 64, h = 64 },
}

SPRITES.state_map = {
  idle = {
    body = "idle_1",
    face = "face_neutral",
  },
  working = {
    body = "working_lean_1",
    face = "face_focused",
  },
  sleeping = {
    body = "sleep_droop",
    face = "face_sleepy",
  },
  rate_limited = {
    body = "rate_limited_slump",
    face = "face_rate_limited",
  },
  recovered = {
    body = "idle_1",
    face = "face_happy",
  },
  low_hunger = {
    body = "idle_1",
    face = "face_low_energy",
  },
  blink = {
    body = "idle_1",
    face = "face_blink",
  },
}

SPRITES.face_aliases = {
  neutral = "face_neutral",
  idle = "face_neutral",
  blink = "face_blink",
  calm = "face_blink",
  sleeping = "face_sleepy",
  sleepy = "face_sleepy",
  focused = "face_focused",
  focus = "face_focused",
  working = "face_focused",
  rate_limited = "face_rate_limited",
  worried = "face_rate_limited",
  recovered = "face_happy",
  happy = "face_happy",
  surprise = "face_surprised",
  surprised = "face_surprised",
  sad = "face_low_energy",
  low_energy = "face_low_energy",
}

return SPRITES
