# Project Garden — Pixygarden Study Plan

Nov 25, 2026

## Goal and ground rules

Study Pixygarden (PS1, 1999) closely enough to understand why it works, then use that knowledge to design Project Garden. The study ends with a small Godot "study build" that recreates the core loop with placeholder shapes. That build is a reference to learn from, not a product.

Ground rules:

- **Rules, not assets.** Record mechanics, timings and behaviors. Never copy art, music, text, names or characters.
- **Observe before explaining.** Write down what happens first, and only then guess why. Mark every guess as a guess.
- **Deterministic is a gift.** The game reportedly has no randomization in evolution, so any experiment you run from a save state should repeat exactly. Use that.
- **Always ask "so what for Garden?"** Every report ends with one line on what it means for your game: keep, break, or question.

What the study produces: six short reports, a data folder of logs and CSVs, a glossary, and the study build. Templates are in "Reports to write" below.

## Setup

Use one emulator with a debugger and Lua scripting for all measurements, and keep a strict save-state library.

| Tool | Use it for | Notes |
| --- | --- | --- |
| PCSX-Redux | Memory viewer, CPU debugger, Lua scripts | Best pick for RAM logging |
| DuckStation | Smooth play sessions, memory scanner | Good for playing and quick searches |
| BizHawk | RAM Search, RAM Watch, Lua, frame advance | Backup if the others misbehave |
| OBS | Recording sessions | Footage for frame-counting timings |

Early builds of the English patch had emulator problems, so check that your patched copy (v1.3 or later) runs stably before you trust any data from it.

**Save-state discipline**

- Name states by situation, not by date: `day01_empty-garden`, `day05_two-pixies-one-flower`.
- Keep a `states.md` index: name, in-game day, what is on screen, why you made it.
- Never overwrite a baseline state. Copy it, then experiment on the copy.

**Claude Code's role**

- Write and maintain the Lua logging scripts.
- Turn raw RAM dumps into CSVs and diff them between experiments.
- Fit curves and propose formulas, then design the next experiment to test them.
- Keep the data folder and the glossary tidy.

Your role is to play, watch, take notes, and decide what matters. Claude Code does the bookkeeping.

## Phase 1: Play notes

Play the game normally for 3 to 5 sessions and keep a feel journal, before you measure anything. First impressions only happen once, and they are what your own players will have.

After each session, write down:

- **Moments:** what surprised you, delighted you, or annoyed you, with the in-game day.
- **Confusion:** anything you did not understand, and whether finding out later felt rewarding or frustrating.
- **Pace:** when you were actively busy, and when you were just watching. Roughly how long each lasted.
- **Pixie stories:** any little drama you would tell a friend about ("the blue one kept following the red one around").
- **Wants:** things you wished you could do but couldn't.

Deliverable: **Report 1, Feel Journal**. Messy is fine. This one is about the experience, not accuracy.

## Phase 2: Systems map

List every piece of the game and how the pieces affect each other. This becomes the skeleton every later report hangs on.

| Catalogue | What to record for each entry |
| --- | --- |
| Player verbs | Every action (plant, place, move, remove, wait, inspect), its cost, and what it changes |
| Objects | Plants, fungi, rocks and other items: what they need, what they give, how long they last |
| Pixies | Types, life stages, visible stats, what they seem to want |
| World values | Elemental balance (water, earth, fire, wind), time of day, season, any meters on screen |
| Time | How long a day lasts in real minutes, and what happens at the day boundary |
| Progression | What unlocks, when, and what triggers it |
| Fail states | Can anything die, leave, or get stuck? What causes it? |

Then sketch the loops by hand or on a whiteboard: "player plants a flower, flower raises water, water attracts pixie, pixie gains energy, ...". Mark each arrow as **confirmed** (you saw it) or **suspected**.

Deliverable: **Report 2, Systems Map**, with the tables, the loop sketch, and a list of open questions for Phase 4 to answer with numbers.

## Phase 3: Pixie behavior deep dive

This is the most important phase, because pixie behavior is what you love most and what Project Garden will expand on. Treat it like field biology: watch individuals, log what they do, and look for rules.

**Observation protocol**

1. Pick one pixie and follow it for 10 real minutes. Log every action change with a timestamp: idle, move, eat, rest, approach, avoid, react.
2. Note what was near it at each change: which pixies, which objects, and their distance.
3. Repeat for at least 3 pixies of different types, and for the same pixie on different days.
4. Run social pairings from save states: put two specific pixies together and log for 5 minutes. Then swap one of them. Same state, one change.
5. Run object tests: same garden, add one object, and log who notices it, how fast, and what they do.

**Questions to answer**

- **Needs:** What does a pixie seem to want (energy, company, a certain element)? How fast does each need drop, and what refills it?
- **Mood:** What visible signs show mood (hearts, animation, speed)? What triggers each one?
- **Social:** Do pairs have a fixed liking, or does it change over time? Is liking symmetric (A likes B, but does B like A)?
- **Space:** Do pixies have favorite spots? How far do they react to things? Do they avoid crowds?
- **Decisions:** When two needs compete, which wins? Is it the same every time?
- **Lifecycle:** What changes at each life stage, and what triggers evolution?

Keep a **behavior glossary**: one line per behavior you see, with a short name you will reuse ("orbiting", "sulking", "flower-hogging"). It becomes your Project Garden vocabulary later.

Deliverable: **Report 3, Pixie Behavior**, with logs, the glossary, and your best guess at each pixie's decision rules written as plain if/then statements.

## Phase 4: Numbers

Find the hidden values in RAM, then run controlled experiments until you can predict what the game will do. Only measure what Reports 2 and 3 flagged as open questions, or this phase never ends.

**Finding values in RAM**

1. Pick a value that changes visibly, like a pixie's energy or a meter on screen.
2. Use the memory scanner: search, let the value change, search for "changed" or "decreased", and repeat until a few addresses remain.
3. Watch the candidates while you play to confirm which one is real.
4. Look at the bytes around it. Per-pixie stats usually sit together in a block, repeated once per pixie at a fixed stride. Find one block and you have found them all.
5. Write every confirmed address in a `ram_map.md` with its size, meaning, and how you confirmed it.

**Logging**

Have Claude Code write a Lua script that dumps the mapped values once per in-game tick (or every N frames) to a CSV. One row per tick, one column per value, plus the frame number.

**Controlled experiments**

- Start from a named save state, change one thing, run the same number of frames, and log.
- Change the variable in steps (0, 1, 2, 3 flowers) to see whether the effect is linear, capped, or has thresholds.
- Repeat the baseline once to confirm the run is identical. If it isn't, something random or input-dependent is going on, and that is worth knowing.

**Timings to measure**

- Real seconds per in-game day, and frames per tick.
- How long each need takes to drain and refill.
- Time from a change (new plant) to the first pixie reaction.
- Time per life stage, and how evolution timing shifts with conditions.

Deliverable: **Report 4, Numbers**, with the RAM map, the CSVs, charts of the key curves, and candidate formulas. Mark each formula as tested or untested.

## Phase 5: Camera, presentation and feel

Study how the game frames its world. Your multi-camera idea depends on this, so look closely at how the original shows you what matters.

- **Framing:** What is in view by default? How much of the garden can you see at once? Is anything ever off-screen on purpose?
- **Camera moves:** Does it pan, zoom, or cut? How fast, and with what easing? Count frames from recordings.
- **Depth:** The PS1 version uses layered diorama backgrounds with parallax. Note how many layers, and how far each one moves.
- **Readability:** How do you tell pixies apart? How do you see their mood from a distance? What sounds go with which behaviors?
- **Interface:** Every menu and screen, how many presses each action takes, and what information is always visible.
- **Mood:** Music changes, lighting over the day, and idle animations that make the place feel alive.

The PC-98 original reportedly framed the garden inside a wooden camera box, with fairies visible only through it. If you can find footage of that version, compare the two. It is a direct ancestor of your camera idea.

Deliverable: **Report 5, Presentation**, with short clips or GIFs, frame counts for camera moves, and a screen-by-screen UI map.

## Phase 6: Context research

Find out who made the game, where the idea came from, and what they were reaching for. Known so far:

| Fact | Source |
| --- | --- |
| PS1 release September 30, 1999, published by Escot | [CDRomance](https://cdromance.org/psx-iso/pixy-garden-jenglish-patched/) |
| Remake of a 1995 PC-98/Windows game | [Hardcore Gaming 101](https://www.hardcoregaming101.net/pixygarden/) |
| No randomization in evolution conditions | [Hardcore Gaming 101](https://www.hardcoregaming101.net/pixygarden/) |
| First print had a second CD with a video interview | [Hardcore Gaming 101](https://www.hardcoregaming101.net/pixygarden/) |
| Fairy designs by CHOCO. The extra disc has a CHOCO interview | [Gnosisonic review](https://gnosisonic.wordpress.com/2019/06/23/pixy-garden/) |
| PC-98 original made by the team behind Mercurius Pretty. A different team made the PS1 version | [Gnosisonic review](https://gnosisonic.wordpress.com/2019/06/23/pixy-garden/) |
| English patch by kazetrigger, v1.3 in July 2026 | [romhacking.net](https://www.romhacking.net/translations/7619/) |

**To do**

- [ ] Get the extra disc interview translated or subtitled. It is the best primary source on how the idea came about.
- [ ] Find PC-98 footage and any magazine coverage from 1995 and 1999. Japanese sources will have more.
- [ ] Play or watch Mercurius Pretty, the sibling raising sim from the original creators, and note shared design habits.
- [ ] Ask kazetrigger about the game's data formats and anything surprising found during translation.
- [ ] Read the Hardcore Gaming 101 article in full once the site is back up. It was down for maintenance on 2026-11-25.

Deliverable: **Report 6, Context**, with a timeline, the people involved, and the design intent in their own words where you can find it.

## Reports to write

Six reports, one per phase, plus a final synthesis. Keep each one short: 1 to 4 pages and the data folder behind it.

| # | Report | Core question | Contents |
| --- | --- | --- | --- |
| 1 | Feel Journal | What is it like to play? | Session notes, moments, pace, pixie stories |
| 2 | Systems Map | What are the parts, and how do they connect? | Catalogue tables, loop sketch, open questions |
| 3 | Pixie Behavior | How do pixies decide what to do? | Logs, behavior glossary, if/then rules |
| 4 | Numbers | What are the actual values and timings? | RAM map, CSVs, curves, candidate formulas |
| 5 | Presentation | How does it show the world? | Clips, camera frame counts, UI map |
| 6 | Context | Who made it, and why? | Timeline, people, design intent |
| 7 | Synthesis | What do we take into Project Garden? | Keep / break / question list, study build notes |

**Template for every report**

```markdown
# Report N: <name>
Date · Game version (patch v1.x) · Emulator

## Summary
Three sentences: what you found.

## Findings
Each finding: what you saw, how you know (save state, log, clip), confirmed or suspected.

## Open questions
What you still do not know, and how you would find out.

## So what for Garden
Keep: ...
Break: ...
Question: ...
```

**Suggested folder layout**

```
pixygarden-study/
  reports/        01-feel.md ... 07-synthesis.md
  states/         save states + states.md
  scripts/        Lua loggers
  data/           CSVs, one folder per experiment
  clips/          recordings and GIFs
  ram_map.md
  glossary.md
```

## From study to Project Garden

The study ends with two things: a small Godot study build that recreates the core loop, and a synthesis report that decides what carries over.

**The study build (placeholder shapes only)**

- One garden, 3 to 4 object types, 2 to 3 pixie types.
- The needs, moods and social rules from Report 3, using the numbers from Report 4.
- A test: put the study build and the original side by side from the same starting setup. If they behave alike, you understood the rules. Where they don't, you found what you missed.
- Keep it in its own folder. Project Garden starts fresh and borrows ideas from it, not code.

**Your multi-camera concept: what to look for during the study**

Your idea is several cameras placed around the garden, pixies that move between areas and hide when they're uncomfortable, and clicking a spot to pan there and interact. The study can feed it directly:

- **Comfort:** Report 3's needs and social rules are what will make a pixie decide to hide. Note everything that seems to make a pixie uneasy in the original.
- **Space:** Note how far pixies travel and whether they have favorite spots. Hiding needs places to hide and reasons to come out.
- **Attention:** With several cameras, the player can't watch everything. Note which events in the original you would hate to miss. Those need a cue, like a sound or an icon, that pulls the player's camera over.
- **Presence:** Does watching or touching a pixie change its behavior in the original? If not, that is a big opportunity: pixies that act differently when they think nobody is looking.

**Synthesis (Report 7)**

For each major mechanic, choose one:

- **Keep:** it works, and it fits your game.
- **Break:** change it on purpose, and say why.
- **Question:** you don't know yet. Prototype it.

When Report 7 is done, the study is done. Everything after that is Project Garden.
