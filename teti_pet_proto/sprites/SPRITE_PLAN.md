# Teti Sprite Plan

This document locks the first production sprite structure for `teti_pet_proto`.
The goal is to move Teti from primitive placeholder drawing toward a stable 3/4-view, 2.5D desktop pet sprite system that still fits Usagi's pixel-perfect 2D runtime.

## Visual Target

Teti should read as a small warm-orange desk companion:

- 3/4 view rounded cube body.
- Clear outer shell plus recessed inner screen.
- Four short blocky feet with small bounce offsets.
- Small side knobs on left and right.
- Minimal black-purple pixel face.
- Separate ground shadow.
- Low-noise 2.5D volume: top bevel, side depth, soft inner-screen recess, clear silhouette.

The sprite language should stay warm, quiet, and readable at the current game size of `320x180`.

## Runtime Atlas

Use one transparent PNG:

```text
teti_pet_proto/sprites/sprites.png
size: 256x192 px
filtering: nearest / point
alpha: straight transparent
scale in Usagi: 1x
```

Draw all runtime sprites at integer coordinates. Avoid fractional scale, fractional rotation, and subpixel offsets.

Generated sprite files:

| File | Purpose |
| --- | --- |
| `production_template.png` | Standard production grid template. |
| `production_template_calibration.png` | Engineering calibration overlay with cell grid, body baseline, body center, face center, eye axis, mouth axis, and shadow guide. |
| `sprites_reference.png` | Softer design-reference sheet preserved for visual direction. Do not use this as the default runtime atlas. |
| `sprites.png` | Clean hard-edge runtime atlas. This is the sheet Lua should consume first. |

## sprites.png Partition Sketch

```text
sprites.png 256x192

x=0        64       128      192      256
y=0   +--------+--------+--------+--------+
      | body_  | body_  | body_  | shadow |
      | front  | top    | side   | ground |
      | _3q    |        |        |        |
y=64  +----+---+----+---+----+---+----+---+
      |face|face|face|face|face|face|face|face|
      |neut|blink|sleep|focus|rate|happy|sad |surp|
y=96  +----+---+----+---+----+---+----+---+
      |tail|zzz |zzz |star|star|spark|conf|screen|
      |    |1   |2   |1   |2   |le  |etti|clear |
y=128 +--------+--------+--------+--------+
      | idle_1 | sleep_ | rate_  |recover |
      |        | droop  | slump  | stand  |
y=192 +--------+--------+--------+--------+
```

The top row and bottom row use `64x64` cells. The middle rows use `32x32` cells.
Keep at least 1 px transparent padding inside each cell to avoid visual bleed if the app is ever scaled.

## Required 12 Key Sprites

| Sprite | Atlas Rect | Anchor | Notes |
| --- | ---: | ---: | --- |
| `body_front_3q` | `0,0,64,64` | `32,58` | Primary standing body, 3/4 front view. Includes shell, bevel, side depth, side knobs, and neutral feet silhouette if used as a whole-body base. |
| `body_top` | `64,0,64,64` | `32,24` | Top bevel/volume reference. Can be used for future squash, turn, or lighting variants. |
| `body_side` | `128,0,64,64` | `32,58` | Side-depth reference for future left/right turn poses. |
| `shadow_ground` | `192,0,64,32` | `32,16` | Independent soft oval/block shadow. Draw before feet/body. |
| `face_neutral` | `0,64,32,32` | `16,16` | Square eyes, original three-block nose-mouth. |
| `face_blink` | `32,64,32,32` | `16,16` | Closed eye line, same low mouth group. |
| `face_sleepy` | `64,64,32,32` | `16,16` | Drooped/closed eyes and softened nose-mouth. |
| `face_focused` | `96,64,32,32` | `16,16` | Short angular brows, squint/flat eyes, long bridge nose. |
| `face_rate_limited` | `128,64,32,32` | `16,16` | Tired or constrained expression. Use with slumped body, not alone. |
| `idle_1` | `0,128,64,64` | `32,58` | Whole-body idle frame. Slightly upright and balanced. |
| `sleep_droop` | `64,128,64,64` | `32,58` | Whole-body lowered pose. Body weight shifts down; feet tuck closer. |
| `rate_limited_slump` | `128,128,64,64` | `32,58` | Whole-body collapsed pose. Body squashes and leans; screen stays visible. |
| `working_lean_1` | `192,128,64,64` | `32,58` | Whole-body working pose. Slight forward/right lean; same foot baseline. |

Runtime v1 should render whole-body pose sprites plus face overlays and shadow. `body_top` and `body_side` are structure references in v1, not mandatory runtime layers. Do not try to compose the first runtime Teti from `body_top + body_side` until explicit masks, occlusion order, and attachment anchors are defined.

Recommended reserve cells:

| Sprite | Atlas Rect | Purpose |
| --- | ---: | --- |
| `face_happy` / `face_recovered` | `160,64,32,32` | Recovery confetti and happy state. |
| `face_surprised` | `192,64,32,32` | Future event reaction. |
| `face_low_energy` | `224,64,32,32` | Low hunger state. |
| `face_screen_clear` | `224,96,32,32` | Opaque inner-screen cleanup tile drawn before `face_*` so baked pose faces cannot show through. |

## Part Crop Suggestions

These are recommended local crop boxes inside the `64x64` body cells.
They keep the body/face/feet/shadow structure consistent when converting to Usagi draw calls.

### `body_front_3q` Local Crops

| Part | Local Crop | Purpose |
| --- | ---: | --- |
| `body_outer` | `4,2,60,54` | Main rounded orange shell plus 3/4 side depth. |
| `body_inner` | `13,14,42,34` | Recessed deep-orange face screen and inner bevel. |
| `feet` | `7,48,52,16` | Four short feet. Keep separated and blocky. |
| `side_knobs` | `0,21,64,20` | Left and right side knobs; can be split into `0,23,8,16` and `56,21,8,16`. |
| `top_bevel` | `8,2,50,12` | Bright top edge and top plane. |

### Independent Layer Crops

| Layer | Atlas Rect | Draw Offset From Body Anchor |
| --- | ---: | ---: |
| `shadow` | `192,0,64,32` | `-32,+2` |
| `face_*` | row `y=64`, `32x32` cells | `-16,-41` from body anchor, or centered in `body_inner`. |
| `bubble_tail_small` | `0,96,32,32` | Small speech bubble tail. |
| `zzz_mark_1` | `32,96,32,32` | Sleeping effect mark. |
| `zzz_mark_2` | `64,96,32,32` | Sleeping effect alternate. |
| `crash_star_1` | `96,96,32,32` | Rate-limited crash star. |
| `crash_star_2` | `128,96,32,32` | Rate-limited crash star alternate. |
| `sparkle_1` | `160,96,32,32` | Recovery sparkle. |
| `confetti_1` | `192,96,32,32` | Confetti particle reference. |
| `face_screen_clear` | `224,96,32,32` | Opaque screen cleanup tile, drawn at the same top-left as `face_*`. |

If drawing whole-body pose sprites (`idle_1`, `sleep_droop`, `rate_limited_slump`), draw them as a single sprite plus the independent shadow. If drawing layered sprites, use `body_front_3q + face_* + feet_* + shadow`.

Current runtime-first constants:

```lua
SPRITE_ATLAS_W = 256
SPRITE_ATLAS_H = 192
CELL_64 = 64
CELL_32 = 32
BODY_BASELINE_Y = 58
BODY_ANCHOR_X = 32
FACE_OFFSET_X = 16
FACE_OFFSET_Y = 12
SCREEN_CLEAR_OFFSET_X = FACE_OFFSET_X
SCREEN_CLEAR_OFFSET_Y = FACE_OFFSET_Y
FACE_CENTER_X = 16
FACE_CENTER_Y = 16
FACE_EYE_AXIS_Y = 12
FACE_MOUTH_AXIS_Y = 22
```

`FACE_OFFSET_X/Y` is the top-left draw offset of a `32x32` face cell inside a `64x64` body cell. All face overlays must share this offset. Do not infer per-face offsets from each face's alpha bounds.

## Face Placement Rules

The face must keep the proportions from the reference image:

- Face cell size: `32x32`.
- Eye row: around `35-38%` down from face cell top.
- Nose-mouth row: around `68-72%` down from face cell top.
- Eye distance: approximately `16 px` center-to-center.
- Square eyes: `4x5 px`.
- Nose-mouth group width: `18-22 px`.
- Brow changes should do most of the emotional work: angle, height, length.
- The face should stay black-purple, not pure black, so it remains warm against the orange screen.

## State To Sprite Mapping

| Runtime State | Body/Pose Sprite | Face Sprite | Motion |
| --- | --- | --- | --- |
| `idle` | `idle_1` or `body_front_3q` | `face_neutral` | Slow breath, 2 px bounce, 1 px sway, occasional blink. |
| `working` | `working_lean_1` | `face_focused` | Slight forward lean, monitor glow. |
| `sleeping` | `sleep_droop` | `face_sleepy` | Lowered body, slower breath, sleep bubble. |
| `rate_limited` | `rate_limited_slump` | `face_rate_limited` | Collapsed/slumped, crash stars, countdown. |
| `recovered` | `idle_1` or `recovered_stand` | `face_happy` | Stand-up frame and confetti. |
| low hunger | `body_front_3q` | `face_sad` | Slower animation; bowl visibly low. |
| blink overlay | current body | `face_blink` | 100-140 ms replacement face frame. |

## Animation Guidance

Keep animation intentionally small:

- Idle: `idle_1` plus integer `y` offset up to `-2` and a 1 px side-to-side weight shift.
- Blink: swap only face to `face_blink`.
- Working: draw body `x + 1`, screen/face `x + 1`, no rotation unless a dedicated lean sprite is added.
- Sleeping: swap to `sleep_droop`; reduce bounce to 0 or 1 px.
- Rate-limited: swap to `rate_limited_slump`; keep countdown and stars as runtime effects.
- Recovered: show `face_happy` for about 2 seconds while confetti plays.

## Usagi Rendering And Clarity

Recommended runtime size:

- Full Teti standing sprite: `64x64`.
- On-screen body height including feet: roughly `58-64 px`.
- Shadow: `64x32`, drawn first.
- Face overlays: `32x32`, drawn after body inner/screen.
- Draw positions must be integers.
- Use nearest-neighbor sampling.
- Keep `pixel_perfect = true`.
- Do not scale individual sprites by non-integer values.
- If high-resolution art is needed, create a separate master sheet at `512x384` and downsample deliberately to the `256x192` runtime sheet.

Suggested Usagi composition order:

```lua
draw_sprite("shadow_ground", x - 32, y - 16)
draw_sprite("body_or_pose", x - 32, y - BODY_BASELINE_Y)
draw_sprite("face_screen_clear", x - 32 + FACE_OFFSET_X, y - BODY_BASELINE_Y + FACE_OFFSET_Y)
draw_sprite("face_state", x - 32 + FACE_OFFSET_X, y - BODY_BASELINE_Y + FACE_OFFSET_Y)
draw_runtime_effects()
```

Where `x,y` is the body bottom-center anchor on the tabletop.

## Extension Rules

Future sprites should continue this structure language:

- New emotions should first add `face_*` cells.
- New posture changes should add whole-body pose cells in the `64x64` row.
- New accessories should live in separate `32x32` cells and attach to body anchors.
- Do not mix UI assets, weather particles, or monitor graphics into this character atlas.
- Keep the body silhouette stable so Teti feels like one consistent character across states.
