# Project Garden — Reference & Vertical Slice Roadmap

Nov 26, 2026 · @Pedro

> Copy kept in the study repo as a reference. The Godot slice itself will live in its own repo
> (see M0). The "To verify in the emulator" list feeds the study's open questions.

We are building one playable garden in Godot that works like a Pixygarden garden, using our own
layout and free placeholder assets. It's the foundation Project Garden grows from: more
interactions, a bigger garden and several viewpoints come later. This doc is the reference for
what to build and the task list for building it.

"Recreate one level" means recreating the rules, not the content. Pixies, items, elements and
timing should behave the way they do in the original. The map, art, names and sounds are all
ours or Kenney's. Nothing from the game's files goes into the build or the repo.

## Mechanics reference

The PS1 game plays more like an aquarium than a raising sim. You build a garden, the fairies grow
from its environment, and then you send them to planets to raise each planet's spirit power
before a deadline. Japanese sources fill in most of the systems. Social behavior and timing are
still thin.

| System | How it works in the PS1 version | Confidence |
| --- | --- | --- |
| Spirit power | Four elements: earth, water, wind, fire. Earth opposes wind, water opposes fire. Each caps at 999 | Documented |
| Goal | 6 planets, played in any order. Combined spirit power must reach 3,400 before the colonists arrive. Harder planets get longer deadlines | Documented |
| Planet areas | 4 areas per planet, each boosting certain elements | Documented |
| Gardens | 5 types: 1 balanced, 4 specialized in one element | Documented |
| Temperature and music | The garden's temperature and music decide which element grows more easily | Documented |
| Objects | Plants and other objects raise the spirit power of fairies near them | Documented |
| Transfer | A Transfer object feeds spirit power to fairies within its range | Documented |
| Roster | 7 fairies per planet, all starting as the weak White Fairy | Documented |
| Birth | Fairies start as pupae floating in an orb | Documented |
| Hands-on | You can pick up a fairy and drop it anywhere. Otherwise you have no direct interaction | Documented |
| Evolution | You trigger it whenever you like. The path branches on the four element values. 29 types in total. Thresholds stay hidden until a fairy has evolved once, and evolving too early causes devolution | Documented |
| Blessing | A fairy in a good mood boosts the stats of nearby objects | Documented |
| Modus | A fairy can create a Modus, an item placed on a planet instead of the fairy, which expires after a while | Documented |
| Events | 32 regular events, triggered by conditions while fairies are on a planet. Logged in an Appendix. Some need counterintuitive setups, like a fire fairy in a water area | Documented |
| Social | Sources mention fairies communicating through song and dance, and different types having children, but not how it works | Mentioned only |
| Timing | Day length, tick rate, deadline lengths | Unknown |

### What players disliked

The main Japanese review site rates the PS1 version as boring, and its complaints are a
ready-made list of things to fix:

- Too little to do. Most of the time goes into carrying wandering fairies back into Transfer range.
- Events repeat across planets and freeze play with 8 to 10 seconds of blackout and loading each time.
- Hidden thresholds make evolution feel like guesswork, and guessing wrong is punished.
- The balanced garden is so strong that the specialized ones have no reason to exist.
- A deadline fights the aquarium feel. Calm watching and a ticking clock pull in opposite directions.

### The PC-98 original had a richer behavior layer

The 1995 original had much of the social life you want, which the PS1 remake dropped or hid:

- Temperature as needs: air and water are each set from 0 to 40 °C. Fire fairies want 30 °C or
  more, water fairies want it cool, wind fairies want about 20 °C. A bad match angers them, and
  can kill them.
- Mood marks over heads: thinking, happy, inspired, realization, displeased, defeated, trouble.
- Fights: fairies in a bad mood or the wrong environment fight more, and fights lower a BODY stat
  that can reach zero.
- Jokers: a fairy whose element power passes a threshold turns rogue. It ignores commands and
  picks fights, so you have to keep others away from it.
- Music with effects: different tracks trigger fire and whirlwinds, item searching, flying and
  dancing, or rest.
- Lessons and items: stone tablets raise stats but annoy fairies if given too often. Fairies find
  items more often with higher intelligence, and each element has favorite gems.
- Unfinished ideas: for the 1998 Windows remake, the developers said they still couldn't add
  small animals like beetles and frogs, or plants that grow. Those are free ideas for Project
  Garden.

So the best base for Project Garden is the PS1 version's structure and presentation plus the
PC-98 version's behavior layer, minus the chores and the waiting that players complained about.

## Visual reference

The look to aim for is a small handmade diorama: a garden stage in front of layered scenery,
seen from a fixed, slightly raised angle. These are notes on the style we want, in our own terms.
We copy no art.

- Stage and backdrop: a playable garden in the foreground, with 2 to 3 scenery layers behind it
  (water, trees, hills in mist) that move at different speeds when the camera pans.
- Readable little creatures: pixies are small, but each type has a distinct color and silhouette.
  Mood shows through motion (bobbing, speed, drooping) and small emote bubbles.
- Soft and calm: gentle palette, soft light that shifts over the day, slow ambient motion
  everywhere (swaying plants, drifting particles).
- Elements are visible: a toggle overlay tints the ground by element (earth brown, wind pale
  green, fire orange, water blue), so the invisible systems become readable.

In Godot terms: a 3D garden with a fixed angled camera, Kenney Nature Kit models, primitive-shape
pixies with eyes, and background layers as large sprites or low-detail meshes.

## The slice

One garden, one fixed camera, about 30 minutes of play that shows the core loop working.

| In the slice | Count | Notes |
| --- | --- | --- |
| Garden | 1 | Our own layout, roughly 20 × 20 m |
| Pixie types | 4 | One per element, each with 1 evolution for now |
| Placeable items | 6 to 8 | Plants, rocks, a water feature. Each carries elemental values |
| Transfer towers | 2 to 3 | Pass item elements to nearby pixies |
| Player actions | 4 | Place item, remove item, pick up and drop a pixie, inspect |
| Needs | 2 | Energy and company |
| Social | 1 rule set | Affinity score per pair, changed by time spent together |
| Planet balance | 1 meter | Garden-wide element balance, shown on screen |

Out of scope for now: multiple cameras, hiding, story, missions, saving, menus, sound design and
the full evolution tree. These are Project Garden features, and the slice should make room for
them without building them.

## Asset kit

Download these Kenney packs into `assets/kenney/<pack-name>/`. They are all CC0, so they're free
to use and safe to commit, with credit appreciated but optional. Pixies need no download: they're
Godot primitive shapes (sphere or capsule) with two little eye meshes, colored by element.

| Priority | Pack | Use it for |
| --- | --- | --- |
| Must | Nature Kit (3D, 330 models) | Trees, plants, mushrooms, rocks, ground pieces for the garden and the items |
| Must | Particle Pack (80 sprites) | Element auras, tower transfer beams, sparkles, the pupa orb glow |
| Must | Emotes Pack (480 icons) | Mood bubbles over pixies: hearts, sad, angry, sleepy |
| Should | UI Pack | Buttons, panels and the element meter |
| Should | Game Icons | Item and action icons for the placement menu |
| Nice | Prototype Textures | Grid floor and test surfaces in the early milestones |
| Nice | Interface Sounds | Clicks and placement sounds, if we want any audio |

The "Should" and "Nice" packs are listed by name only. Check their exact names on kenney.nl. A
ready-made Godot version of the Particle Pack is also on the Godot Asset Library.

## Milestones

Eight milestones, each one playable when it's done. A milestone is complete when every box is
ticked. Each one ends with a quick playtest so problems surface early.

### M0: Project setup
- [ ] New Godot 4 project in its own repo, separate from pixygarden-study
- [ ] Same git rules as the study repo: no AI attribution, CLAUDE.md and .claude/ gitignored
- [ ] Folders: scenes/, scripts/sim/, scripts/view/, data/, assets/kenney/
- [ ] Kenney packs from the asset kit downloaded and imported
- [ ] A CREDITS.md listing the Kenney packs

### M1: Garden and camera
- [ ] Ground plane of about 20 × 20 m using prototype textures
- [ ] Fixed, angled camera with slow pan limits and a little zoom
- [ ] 2 to 3 background layers with parallax when the camera pans
- [ ] Day lighting cycle on a timer
- [ ] Playtest: does the garden feel like a little stage?

### M2: Simulation core
- [ ] Sim runs on a fixed tick, separate from rendering, with pause and 1×, 4×, 16× speed
- [ ] One seeded random number generator for the whole sim
- [ ] Element field: 4 grids (earth, wind, fire, water) over the garden
- [ ] Debug overlay that tints the ground by element
- [ ] Headless test that runs 1,000 ticks twice and confirms identical results

### M3: Items and towers
- [ ] Item data as Resources: model, element values, radius
- [ ] 6 to 8 items built from Nature Kit models
- [ ] Place and remove items with the mouse, snapped to a grid
- [ ] Items push their elements into the field around them
- [ ] Transfer towers that collect from items in range and pass it to pixies in range, with a particle beam
- [ ] Playtest: is it clear what each item does?

### M4: Pixies, basic life
- [ ] Pixie data as Resources: element leaning, speed, traits
- [ ] Pupa orb that hatches after a set time
- [ ] Pixie body: primitive shape, eyes, element color, bobbing animation
- [ ] Energy need that drains over time and refills near flowers, rocks or towers
- [ ] Choosing what to do by scoring nearby options against needs (utility AI)
- [ ] Pick up a pixie, carry it, and drop it anywhere
- [ ] Inspect panel showing a pixie's stats, needs and current action
- [ ] Playtest: do the pixies feel alive with just one need?

### M5: Social life
- [ ] Company need: loneliness rises when alone, falls near liked pixies
- [ ] Affinity score per pixie pair, starting from element compatibility
- [ ] Affinity changes with time spent together and with bumps or competition for the same spot
- [ ] Mood spreads a little to nearby pixies
- [ ] Emote bubbles for hearts, annoyance, sadness and sleep
- [ ] Short memory of recent events per pixie, shown in the inspect panel
- [ ] Playtest: do friendships and rivalries show up on their own?

### M6: Growth and the planet
- [ ] Pixie stats grow from the elements they absorb
- [ ] One evolution per type, triggered by stat thresholds, with a visual change
- [ ] Garden-wide element balance meter on screen
- [ ] One simple event that fires when the garden reaches a balance condition
- [ ] Playtest: does steering a pixie toward an evolution feel rewarding?

### M7: Slice complete
- [ ] 30-minute playthrough without bugs or dead ends
- [ ] Tuning pass using numbers from the study where we have them
- [ ] Short write-up: what worked, what didn't, what Project Garden should change
- [ ] Tag the release as slice-1.0

## To verify in the emulator

The slice makes some guesses so we can start building now. Check these in the game, or from
memory, and update the build when the answers come in.

- [ ] How social behavior works in the PS1 version: song, dance, and fairies having children
- [ ] Does each pixie have one element, or a mix of all four?
- [ ] How far a transfer tower reaches, and whether it feeds one pixie or all of them in range
- [ ] Whether pixies react to each other at all, or only to items
- [ ] What visibly shows a pixie's mood
- [ ] How long a pupa takes to hatch, and how long a day lasts
- [ ] What triggers events, and what one looks like
- [ ] What temperature does, and how the player changes it

## Sources

- Hardcore Gaming 101: Pixygarden: elements, pupa orbs, items, transfer towers, picking up
  pixies, 20+ evolutions, five gardens. The site was down for maintenance on 2026-11-26, so this
  came from search excerpts.
- PSX Data Center: SLPS-02290: four elemental fairies, temperature and plants, events, missions
- TheGamesDB: Pixygarden: restoring a ruined planet by balancing the four elements
- LaunchBox Games Database: the pixy tree
- romhacking.net: English patch v1.3: says 7 fairies, which conflicts with the 4 above
- Gnosisonic review: diorama backgrounds, parallax, tone
- Kenney Nature Kit, Particle Pack, Emotes Pack: all CC0

Japanese sources (added 2026-11-26):

- Game Catalog @Wiki: ピクシーガーデン: the most detailed rundown of PS1 systems, numbers, events and complaints
- Japanese Wikipedia: ピクシーガーデン: setting, fairy lineage, song and dance, cross-type children
- refuge.tokyo: PC-98 Pixy Garden: the PC-98 manual's mechanics, including temperature, moods, fights and Jokers
- PC Watch, Feb 1998: Windows remake preview and the features the developers couldn't add
- Staff credits: PS1 credits, including game design by Yoshiaki Wakai
