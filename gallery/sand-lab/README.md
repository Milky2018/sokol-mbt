# Sand Lab

![Sand and water falling into a valley at sunset](preview.png)

Run from the repository root with a desktop graphics backend enabled.

```sh
moon run gallery/sand-lab --release
```

Build a stone channel, fill it with water and pour sand into it. Sand sinks
through water. Plants absorb water to grow, fire spreads through plants, and
water turns flames into rising steam.

| Control | Action |
| --- | --- |
| Left click or drag | Paint with the selected tool |
| Right click or drag | Erase |
| 1–6 | Sand, water, plant, fire, stone, eraser |
| Scroll or press `[` / `]` | Change brush radius |
| Space | Pause or resume physics. Painting still works while paused. |
| C / R | Clear the sandbox / restore the opening scene |
| Esc | Quit |

The simulation runs at 60 steps per second on a 288 × 138 grid. Each frame,
MoonBit draws the scene and toolbar into an RGBA8 image. Sokol uploads it as
a transient texture and draws one full-screen triangle with nearest filtering.

Run `moon test gallery/sand-lab` to check the simulation and input handling
without opening a window.
