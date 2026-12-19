extends Node2D

@export var storm_sample: SoundSample


func _ready() -> void:
    print("MURMURWAKE is running!")
    SoundInventoryManager.sound_emitted.connect(_on_sound_emitted)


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

    elif event.is_action_pressed("emit_wind"):
        if SoundInventoryManager.emit_sound(&"wind"):
            print("Emitting sound: Wind")
        else:
            print("No Wind sound available in inventory.")
    elif event.is_action_pressed("emit_rain"):
        if SoundInventoryManager.emit_sound(&"rain"):
            print("Emitting sound: Rain")
        else:
            print("No Rain sound available in inventory.")


func _on_sound_emitted(sample: SoundSample) -> void:
    if sample == null:
        return

    if sample.audio_stream == null:
        print("No audio file assigned for: ", sample.display_name)
        return


    $SoundPlayer.stream = sample.audio_stream
    $SoundPlayer.global_position = $Player.global_position
    $SoundPlayer.play()
    