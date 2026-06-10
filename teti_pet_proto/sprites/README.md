# Sprite placeholders

This prototype draws the Teti body with Usagi primitives so it can stay hot-reload friendly while the shape language is still experimental.

See `SPRITE_PLAN.md` for the production `sprites.png` atlas layout, crop rectangles, and state mapping.

Generated files:

- `production_template.png`: 256x192 grid guide with 64x64 / 32x32 cells, baseline markers, and face-center alignment markers.
- `production_template_calibration.png`: stricter engineering overlay with body baselines, face eye/mouth axes, face centers, and shadow-only bounds.
- `sprites_reference.png`: softer visual reference sheet.
- `sprites.png`: transparent hard-edge runtime atlas following the fixed coordinates from `SPRITE_PLAN.md`.

The current visual target is a warm box-shaped desktop companion:

- rounded outer shell
- inner screen face
- minimal pixel eyes and mouth
- four short feet
- tiny status light and vent marks

Later sprite work can add:

- `sprites.png` at the project root for optional shell variants.
- Screen-face overlays if the primitive face becomes too limiting.
- Monitor icons or bowl variants.
- A custom `font.png` if you want localized text.
