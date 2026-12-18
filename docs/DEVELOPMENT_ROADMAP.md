# MURMURWAKE — Development Roadmap

> Working title: **MURMURWAKE**  
> Engine: Godot 4.8  
> Genre: 2D survival + story RPG  
> Visual direction: detailed atmospheric pixel art  
> Signature mechanic: **Soundweaving** — capture, combine, store, and emit environmental sounds.  
> Planning baseline: **120 core hours + 10 optional stretch hours = 130 planned hours**.

This is a planning estimate, not a claim that these hours have already been worked. Track actual time separately in [WORKING_HOURS.md](WORKING_HOURS.md).

## Project goal

Build a distinctive, polished, playable 2D survival-RPG demo set in a post-apocalyptic abandoned city. Sound is simultaneously a tool, a language, and a risk: the player records environmental sounds, combines sound profiles to solve problems, and must manage the attention that emitted sounds attract.

The first release should be a focused vertical slice. It should prove the core loop and feel complete within its scope rather than attempt a huge unfinished open world.

## Phase plan

| Phase | Work | Planned hours | Exit criteria |
|---|---|---:|---|
| 1. Foundation | Godot project, folder structure, VS Code connection, Git setup, main scene | 8 | Project opens; main scene runs; repository is organised |
| 2. Player | Player scene, movement, collision, animation hooks, camera | 12 | Player moves in four directions and collides correctly |
| 3. Soundweaving core | Sound sample data, capture, sample inventory, two-sound combination, emission | 12 | Player can capture, combine, store, and emit test sounds |
| 4. Acoustic puzzles | Puzzle rules, resonance interaction, doors/mechanisms, feedback and hints | 10 | At least three understandable sound puzzles work |
| 5. Enemies and combat | Hearing detection, patrol/investigate/chase states, basic combat, first boss prototype | 12 | At least one enemy reacts to emitted sounds and can be encountered safely |
| 6. Survival and crafting | Health, stamina, hunger/thirst as scoped, pickups, inventory, recipes | 12 | A complete collect/use/craft survival loop works |
| 7. World and levels | Shelter plus connected city districts, transitions, hazards, loot and navigation | 16 | A compact, navigable vertical-slice world exists |
| 8. Story and quests | Protagonist/NPC dialogue, quest state, story clues, decisions and ending logic | 12 | A short beginning-to-end story arc is playable |
| 9. Art, audio and atmosphere | Pixel art, animations, ambience, sound effects, lighting and visual feedback | 8 | Visual/audio direction is consistent and readable |
| 10. UI and save system | HUD, menus, inventory/crafting UI, journal/map as scoped, save/load | 8 | Player can navigate the UI and resume a saved game |
| 11. Testing and release | Bug fixing, balancing, performance checks, export, screenshots and README | 10 | A playable Windows demo can be shared and tested |
| **Core total** |  | **120** | **Playable demo** |
| 12. Optional stretch | Extra enemy/quest/puzzle, accessibility polish, additional area or content | 10 | Only attempt after core demo is stable |
| **Overall plan** |  | **130** | **Core demo plus optional polish** |

## Recommended dependency order

```text
Foundation
  -> Player movement and collisions
  -> Original player art and animations
  -> Camera and test environment
  -> Sound sample data and capture
  -> Sound inventory and combination
  -> Sound emission and propagation
  -> Enemy hearing and response
  -> Acoustic puzzles
  -> Survival and crafting
  -> World/quest integration
  -> UI and saving
  -> Testing and release
```

Do not start a later system until its prerequisite has a small working test.

## Current checkpoint (2026-12-18)

- Godot 4.8 project created and opened from the GitHub workspace.
- VS Code workspace and Godot Tools integration connected.
- Top-level folders created: `assets/`, `audio/`, `docs/`, `resources/`, `scenes/`, `scripts/`, and `ui/`.
- Main scene created at `res://main.tscn`; `res://scripts/main.gd` prints `MURMURWAKE is running!`.
- Player scene created at `res://scenes/player.tscn` with a `CharacterBody2D` root, `AnimatedSprite2D`, and `CollisionShape2D`.
- Player collision uses a `CircleShape2D` with radius 10.
- Player movement script created at `res://scripts/player.gd` and attached to the Player root.
- Four movement actions (WASD plus matching arrow keys) are configured in the Input Map.
- Player is instanced under Main.
- A one-frame `idle` SpriteFrames animation uses `icon.svg` as a temporary visible placeholder.
- The developer confirmed the character is visible and moves in the running game.
- Initial game files and the player movement/placeholder milestone have been committed and synchronized with GitHub.

### Remaining in the Player phase

- Replace the temporary icon with original Arin pixel art.
- Create idle and four-direction walking animations.
- Add and activate a Camera2D.
- Create test walls/floors and verify collision behaviour against the environment.
- Test diagonal movement and tune speed/feel.

**Progress is not measured as a percentage here.** Mark a task complete only after testing it in the running game.

## Definition of done for the core demo

- A new player can launch the game and understand the controls.
- The player can move, interact, and navigate the prototype area.
- Sound samples can be captured, combined, and emitted through a predictable rule system.
- Emitting sounds has clear consequences in the environment and for enemies.
- At least three sound puzzles are solvable with readable feedback.
- At least one enemy has a testable hearing/investigation behaviour.
- Survival, inventory, and crafting support the core play loop.
- The vertical-slice story can be completed.
- Save/load works for the progress included in the demo.
- The Windows build is tested and the README explains how to run it.

## Working principles

1. Keep the first playable slice small and finishable.
2. Prototype the signature mechanic before expanding the map.
3. Use licensed assets and record attribution/licence details in the project.
4. Commit meaningful, real changes; do not fabricate commits or development time.
5. Record planned time and actual time separately.
6. Update this roadmap when scope changes; explain why in the development log.
