extends Node2D

@export var storm_sample: SoundSample


func _ready() -> void:
    print("MURMURWAKE is running!")


func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("combine_sounds"):
        var _combined: bool = SoundInventoryManager.combine_sounds(
            &"rain",
            &"wind",
            storm_sample
        )

        if _combined:
            print("Combined Rain + Wind: Storm")
        else:
            print("Cannot combine sounds. Check your inventory.")
    
    elif event.is_action_pressed("emit_sound"):
        if SoundInventoryManager.emit_sound(&"storm"):
            print("Emitting sound: Storm")
        else:
            print("No Storm sound available in inventory.")


            