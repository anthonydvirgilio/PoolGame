extends Area3D

@onready var game_manager: Node3D = get_tree().current_scene

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body is RigidBody3D and "is_cue_ball" in body:
		if body.is_cue_ball:
			game_manager.handle_scratch()
		else:
			# Remove numbered ball from memory
			body.queue_free()
