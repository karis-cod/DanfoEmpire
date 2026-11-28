# Mobile UI rules

Apply to every scene in `src/ui/` and `src/scenes/`.

- Portrait only. Base 1080x1920, stretch `canvas_items`, aspect `expand`. Check 16:9 and 20:9.
- Respect notches and safe areas.
- One main action per screen. If the player must read more than one line to know what to do, cut.
- Touch targets at least 48dp (about 126 px at the 1080 base), with gaps so buttons never touch.
- The main action sits in the lower third (thumb zone).
- Every tap answers in under 100 ms: press animation, sound, short vibration where available.
- Text contrast at least 4.5:1. White on note colours only for large bold text.
- Never use colour alone: meters have an icon and a number; gains and losses have a sign and an arrow.
- Cash and the three meters are always visible on screens 2 to 6 (top bar).
- Teach by playing: the first passenger is the tutorial. No text walls.
- Steady 60 FPS on a low-end phone: flat shapes, few draw calls, few particles.
- Use colours from the palette in `docs/DESIGN.md` only.
