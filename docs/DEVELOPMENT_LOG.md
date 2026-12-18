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

### Work completed

- Created the Godot 4.8 project in the local GitHub workspace.
- Created top-level folders: `assets/`, `audio/`, `docs/`, `resources/`, `scenes/`, `scripts/`, and `ui/`.
- Created `res://main.tscn` with a `Node2D` root named `Main`.
- Created `res://scripts/main.gd` and attached it to Main.
- Main script prints `MURMURWAKE is running!`.
- Created `res://scenes/player.tscn` with a `CharacterBody2D` root named `Player`.
- Added `AnimatedSprite2D` and `CollisionShape2D` children to Player.
- Configured the collision shape as `CircleShape2D`, radius 10.
- Created `res://scripts/player.gd` and attached it to the Player root.
- Instanced the Player scene as a child of Main.
- Configured the four Input Map actions: `move_up`, `move_down`, `move_left`, and `move_right`. WASD and corresponding arrow-key directions were checked in the Input Map.
- Created a `SpriteFrames` resource for AnimatedSprite2D, added the project `icon.svg` as one frame, and renamed the animation from `default` to `idle`.
- Ran the Main scene and visually confirmed that the player is visible and responds to movement input.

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

### Problems encountered and fixes

- The Godot Tools extension initially had an invalid editor executable path. The correct Godot 4.8 executable was selected and the Godot editor was launched.
- VS Code initially could not connect to the GDScript language server. Keeping the Godot project open allowed the language server to start and VS Code later showed a connected status.
- The movement script was initially attached to `CollisionShape2D`, which caused a native-type mismatch. It was moved to the `Player` CharacterBody2D root.
- A parse error on the `_physics_process` declaration was corrected. The declaration is now `func _physics_process(_delta: float) -> void:`.
- A temporary `Sprite2D` was added to the Player instance in Main by mistake and then removed. The intended visual node is the `AnimatedSprite2D` inside `player.tscn`.

### Current prototype structure

```text
res://
  assets/
  audio/
  docs/
  resources/
  scenes/
    player.tscn
  scripts/
    main.gd
    player.gd
  ui/
  main.tscn
  project.godot
```

Player scene:

```text
Player (CharacterBody2D) [player.gd]
├── AnimatedSprite2D [SpriteFrames: idle, one temporary icon.svg frame]
└── CollisionShape2D [CircleShape2D, radius 10]
```

Main scene:

```text
Main (Node2D) [main.gd]
└── Player [instance of res://scenes/player.tscn]
```

### Verification status

- [x] Main scene runs and prints `MURMURWAKE is running!`.
- [x] Player scene is instanced under Main.
- [x] Four movement actions are configured in Input Map.
- [x] Player is visible using a temporary one-frame icon placeholder.
- [x] Player movement was visually tested and confirmed by the developer.
- [ ] Replace the temporary icon with original MURMURWAKE pixel art.
- [ ] Create directional idle and walking animations.
- [ ] Add an active Camera2D.
- [ ] Build a test floor/wall layout and verify collisions against the environment.
- [ ] Test diagonal movement and any desired movement tuning.

### Git milestone

- Game foundation and player prototype commit: `feat: add initial MURMURWAKE project and player prototype`.
- Player movement and initial sprite commit: `feat: add player movement and initial sprite`.
- Local and remote history was synchronized after the player movement commit.

### Next steps

1. Replace the Godot icon placeholder with original Arin pixel art.
2. Add idle and four-direction walking animation frames.
3. Add Camera2D and test camera follow.
4. Create a small collision test area.
5. Begin the first abandoned-city environment prototype.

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
