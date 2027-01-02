# MURMURWAKE

A 2D atmospheric survival and sound-based story RPG built in **Godot 4.8** with GDScript.

In a world stripped of natural sound by a phenomenon called **The Silence**, **Arin** searches for his missing sister using a damaged radio and an **Echo Recorder** — capturing, combining, and emitting environmental sounds to solve puzzles, survive enemies, and uncover the truth behind **The Resonant Warden**.

---

## Key Features

- **Soundweaving System** — Collect environmental sounds (**Rain**, **Wind**), combine them into **Storm**, and emit them to unlock acoustic puzzles and alert enemies.
- **5-Level Connected Campaign** — Progress through **Forgotten City**, **Sunken Station**, **Silent Factory**, **Lost Laboratory**, and **Last Signal**, complete with **Resonance Checkpoints** and sound-locked **Level Exits**.
- **Combat & AI** — Directional movement and animations, melee combat with knockback and hit flash, obstacle-aware **SoundSeeker** enemies (patrol, hear, investigate, chase, search, attack), and a 2-phase final boss (**The Resonant Warden**).
- **Separate Survival Inventory & Crafting** — Dedicated resource inventory (`Wood`, `Stone`, `Herbs`, `Scrap`) completely separate from the Sound Recorder, with a pixel-art-inspired **Survival Pack UI**, collection toasts, item inspection, consumable healing, and crafting recipes:
  - Healing Tonic (+45 HP)
  - Field Repair Kit (+25 HP)
  - Wooden Torch
  - Sound Amplifier (+10 ATK while carried)
  - Acoustic Vest (-20% incoming damage while carried)
- **Story & Radio Echoes** — Discover **Radio Echo** transcripts across the campaign revealing the mystery of The Silence and Arin's sister.
- **Main Menu & Save/Load** — Title screen with **New Game**, **Continue**, and **Quit**, backed by JSON save data (`user://murmurwake_save.json`).

---

## Controls

| Action | Key |
|---|---|
| Move | `W` `A` `S` `D` or Arrow Keys |
| Attack | Left Click |
| Emit Rain | `R` |
| Emit Wind | `F` |
| Combine Rain + Wind → Storm | `C` |
| Emit Storm | `E` |
| Open / Close Survival Pack | `I` (or `PACK [I]` button) |
| Close Menus / Dialogue | `ESC` or `SPACE` |

---

## How to Run

### Play the Standalone Build (Windows)
1. Download and extract `MURMURWAKE.exe` (or `MURMURWAKE-windows.zip`).
2. Double-click `MURMURWAKE.exe`.

### Open in Godot 4.8
1. Clone this repository:
   ```bash
   git clone [https://github.com/HaneeshReddy07/the-quiet-between.git](https://github.com/HaneeshReddy07/the-quiet-between.git




