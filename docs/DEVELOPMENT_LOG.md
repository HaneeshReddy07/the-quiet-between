# MURMURWAKE — Development Log

Use this file as a factual record of project decisions, completed work, bugs, fixes, and next steps. Add entries in date order. Only record work that has actually happened.

## Project decisions

- **Title:** MURMURWAKE (working title; clear commercial/title availability before release).
- **Genre:** 2D survival + story RPG.
- **World:** Post-apocalyptic abandoned city.
- **Visual direction:** Detailed atmospheric pixel art.
- **Engine:** Godot 4.8.
- **Language:** GDScript.
- **Editor:** VS Code with Godot Tools.
- **Signature system:** Soundweaving — capture and combine multiple environmental sounds, then emit them to interact with the world. Sound is both useful and risky.

## 2026-12-18 — Setup and first player prototype

### Work recorded from the development session

- Created the Godot 4.8 project in the local GitHub workspace.
- Created top-level folders: `assets/`, `audio/`, `docs/`, `resources/`, `scenes/`, `scripts/`, and `ui/`.
- Created `res://main.tscn` with a `Node2D` root named `Main`.
- Created `res://scripts/main.gd` and attached it to Main.
- Main script prints `MURMURWAKE is running!`.
- Created `res://scenes/player.tscn` with `CharacterBody2D` root named `Player`.
- Added `AnimatedSprite2D` and `CollisionShape2D` children.
- Configured the collision shape as `CircleShape2D`, radius 10.
- Created `res://scripts/player.gd` with four-direction input-based movement code and attached it to the Player root.
- Instanced Player as a child of Main.
- Resolved a script-attachment mistake: the CharacterBody2D script was initially attached to CollisionShape2D; it was moved to Player.
- Resolved a parser issue on the `_physics_process` function declaration.
- Godot Output later showed `MURMURWAKE is running!` and the displayed run had 0 errors and 0 warnings.

### Current code: main.gd

```gdscript
extends Node2D

func _ready() -> void:
    print("MURMURWAKE is running!")
```

### Current code: player.gd

```gdscript
extends CharacterBody2D

@export var speed: float = 150.0

func _physics_process(_delta: float) -> void:
    var input_vector = Input.get_vector(
        "move_left",
        "move_right",
        "move_up",
        "move_down"
    )

    velocity = input_vector * speed
    move_and_slide()
```

### Pending verification

- [ ] Confirm Input Map actions: `move_left`, `move_right`, `move_up`, `move_down`.
- [ ] Test actual player movement in the running main scene.
- [ ] Give the player a visible sprite and animation frames.
- [ ] Add an active Camera2D.
- [ ] Create a small collision test area.

### Notes

The game view was still grey in the screenshot and no visible sprite had been configured. The main startup message proves the Main script ran; it does not prove player movement yet.

## Future entry template

```text
## YYYY-MM-DD — Short task title

### Work completed
- ...

### Tests performed and results
- ...

### Problems and fixes
- ...

### Next steps
- ...

### Commit
- <hash or "not committed">
```
