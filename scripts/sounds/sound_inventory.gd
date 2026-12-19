extends Node
class_name SoundInventory

signal sound_collected(sample: SoundSample)
signal sound_removed(sample: SoundSample)

var collected_sounds: Array[SoundSample] = []


func collect_sound(sample: SoundSample) -> bool:
    if sample == null:
        return false
        
    for collected in collected_sounds:
        if collected.sample_id == sample.sample_id:
            return false 
            
    collected_sounds.append(sample)
    sound_collected.emit(sample)
    return true

func has_sound(sample_id: StringName) -> bool:
    for sample in collected_sounds:
        if sample.sample_id == sample_id:
            return true
    return false

func remove_sound(sample_id: StringName) -> bool:
    for i in range(collected_sounds.size()):
        if collected_sounds[i].sample_id == sample_id:
            var removed: SoundSample = collected_sounds.pop_at(i)
            sound_removed.emit(removed)
            return true
    return false

func get_collected_sounds() -> Array[SoundSample]:
    return collected_sounds.duplicate()