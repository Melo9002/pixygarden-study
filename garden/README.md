# 🌿 garden

My take on one garden, built in Godot 4.7. It recreates the *rules* I learn in the study (how
pixies, items, elements and timing behave) with my own layout and free placeholder assets.
The milestones are in [`../garden-roadmap.md`](../garden-roadmap.md).

```
scenes/         scenes (main.tscn is the entry point)
scripts/sim/    the simulation: ticks, needs, elements (no rendering)
scripts/view/   everything you see: camera, models, emotes, UI
data/           Resources: item and pixie definitions
assets/kenney/  CC0 packs by Kenney
```

Folders with a `.gdignore` (extra model formats, preview renders, Unity samples) are kept for
reference but hidden from Godot, so it only imports the glTF models and transparent PNGs.
