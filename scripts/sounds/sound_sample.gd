extends Resource
class_name SoundSample

@export var sample_id: StringName = &""
@export var display_name: String = "Unknown Sound"
@export_multiline var description: String = ""

@export var audio_stream: AudioStream

@export_range(0.0, 1.0, 0.01)
var disturbance: float = 0.0

@export var tags: Array[StringName] = []