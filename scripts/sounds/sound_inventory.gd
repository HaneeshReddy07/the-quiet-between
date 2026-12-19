extends Node
class_name SoundInventory

signal sound_collected(sample: SoundSample)
signal sound_removed(sample: SoundSample)
signal sound_emitted(sample: SoundSample)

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

func combine_sounds(
    first_id: StringName,
    second_id: StringName,
    result_sample: SoundSample
) -> bool:
    if result_sample == null:
        return false

    if first_id == second_id:
        return false
    
    if has_sound(result_sample.sample_id):
        return false

    if not has_sound(first_id) or not has_sound(second_id):
        return false

    remove_sound(first_id)
    remove_sound(second_id)

    return collect_sound(result_sample)

    
func emit_sound(sample_id: StringName) -> bool:
    for sample in collected_sounds:
        if sample.sample_id == sample_id:
            sound_emitted.emit(sample)
            return true

    return false