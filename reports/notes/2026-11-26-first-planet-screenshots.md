# Notes: first-planet screenshots

2026-11-26 · English patch · 8 screenshots shared by Pedro in chat (not stored in the repo)

All eight were taken on the first planet with "12 days left" on screen. These are raw
observations for Reports 2 (Systems) and 5 (Presentation). They need checking in the emulator
before they count as `confirmed`.

## Presentation

| What I saw | Status |
| --- | --- |
| Camera sits low, close to eye level, looking across the ground | seen in screenshots |
| The play area is a raised slab: grass on top, a cut edge with dark soil showing at the front | seen in screenshots |
| Gentle rolling mounds on the slab, a strip of water in the middle distance | seen in screenshots |
| Walls of tall, thin trees on the sides; misty hills behind; overcast lavender-grey sky; heavy fog | seen in screenshots |
| Small soft glowing orbs (white, pink, green) drift in the air | seen; what they are is unknown |
| The Transfer objects float about a body-height above the ground | seen in screenshots |
| Items sit in a clear case; one shot shows an item being carried near the bottom of the screen | seen in screenshots |

## HUD

| What I saw | Status |
| --- | --- |
| Days left, top right | seen |
| A bar marked 0 to 40 under it, with a marker near 20 | seen. Suspected: garden temperature in °C (the PC-98 manual uses 0–40 °C) |
| A music track name between two note icons | seen. Suspected: the current music setting, which affects element growth |
| Bottom left: the planet's name, a planet icon and four short colored bars (yellow, blue, green, red) | seen. Suspected: the planet's four element levels |
| Bottom right: a minimap made of overlapping squares with a few blue dots and a pink marker | seen. Suspected: the planet's areas and the fairies' positions |
| When an item is selected, a panel shows four signed numbers in the four element colors, plus the item's name | seen |

## Numbers worth testing

- **Items carry values for all four elements, and most are negative.** The same item showed
  `+24, −2, −6, −2` in one shot and `+12, −1, −3, −1` in another. Status: seen.
- **The second reading is exactly half the first, in every element.** Status: suspected. Possible
  causes: distance from something, how long the item has been placed, or the item's state.
  - Test: from one save state, place the item, read the panel, wait N frames, read it again.
    Repeat with the item moved to a different spot.
- **The temperature marker sits near 20.** If the scale really is °C, about 20 °C is what the
  PC-98 version gives as the wind fairies' preference. Status: suspected.

## Open questions

- What are the drifting orbs: pixies seen from far away, spirit power, or decoration?
- What are the two tilted discs with four colored spokes in the top-left of some shots?
- Does the minimap show the 4 planet areas?
