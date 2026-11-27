# 🌱 pixygarden-study

*Field notes from a tiny garden.*

```
        .        *          .
   *        ( o.o )    .        *
      .      > ^ <   ~ hello ~
  ~~~~~🌿~~~~~🍄~~~~~🌸~~~~~🪨~~~~~
```

This is a study of **Pixygarden** (PS1, 1999), a quiet garden game where little fairies grow
from the world you build around them. I watch them, take notes, poke at the numbers and try to
understand *why* the garden feels alive.

What I learn here feeds **Project Garden**, my own original game made in Godot.

> 🧪 **I study the rules, not the content.**
> This repo holds my own notes, measurements and scripts only. No art, music, text or game
> files from Pixygarden live here, and none ever will.

## 🗺️ The plan

The full plan is in [`PLAN.md`](PLAN.md). In short:

| Phase | What I do | Report |
| --- | --- | --- |
| 1 🎮 | Just play, and write down how it feels | Feel Journal |
| 2 🧩 | Map every system and how the pieces connect | Systems Map |
| 3 🧚 | Follow pixies around like a nature documentary | Pixie Behavior |
| 4 🔢 | Find the hidden numbers in memory and test them | Numbers |
| 5 🎥 | Study the camera, the look and the interface | Presentation |
| 6 📚 | Learn who made it, and why | Context |
| 7 🌷 | Decide what to keep, break or question | Synthesis |

The roadmap for the Godot slice is in [`garden-roadmap.md`](garden-roadmap.md).

## 🧺 What's in the basket

```
reports/        the seven reports, one per phase
states/         save-state index (the states themselves stay local)
scripts/        loggers that read values from memory into CSVs
data/           one folder per experiment, with the CSVs inside
ram_map.md      memory addresses I've confirmed
glossary.md     my own names for the behaviors I see
garden/         my take on one garden, in Godot 4.7 (placeholder assets only)
  assets/kenney/  free CC0 packs by Kenney (see CREDITS.md)
```

## 🌼 House rules

- **Observe first, explain later.** Write down what happened, then guess why.
- **Every finding is labeled:** `confirmed` (with evidence) or `suspected`.
- **Experiments repeat:** same save state, same number of frames, one change.
- **Every report ends with "So what for Garden?"** Keep, break or question.

## 💌 Thanks

To the original creators of Pixygarden, and to kazetrigger for the English fan translation that
made this study possible.

---

*Status: Phase 0, setting up. The fairies are still pupae.* 🫧
