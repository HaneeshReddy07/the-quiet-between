extends Area2D
class_name RadioEcho

@export var speaker: String = "DAMAGED RADIO — ECHO #1"
@export_multiline var message: String = "Arin... if you can hear this, follow the Storm frequency past the Forgotten City."

var triggered: bool = false
var _bob_time: float = 0.0

@onready var visual: Polygon2D = $Polygon2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if visual != null:
		visual.color = Color(0.96, 0.78, 0.34, 0.92)


func _process(delta: float) -> void:
	if triggered or visual == null:
		return
	_bob_time += delta * 3.0
	visual.position.y = sin(_bob_time) * 3.0


func _on_body_entered(body: Node2D) -> void:
	if triggered or not body.is_in_group("player"):
		return
	triggered = true
	if visual != null:
		visual.color = Color(0.40, 0.45, 0.50, 0.55)

	var scene_root := get_tree().current_scene
	if scene_root == null:
		return

	var hud_root: Node = scene_root.get_node_or_null("HUD/HUDRoot")
	if hud_root == null:
		print(speaker, ": ", message)
		return

	var box = hud_root.get_node_or_null("DialogueBox")
	if box == null:
		box = load("res://scripts/ui/dialogue_box.gd").new()
		box.name = "DialogueBox"
		hud_root.add_child(box)
	box.show_dialogue(speaker, message)
