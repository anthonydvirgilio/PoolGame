extends RigidBody3D

@export var is_cue_ball: bool = false

func _physics_process(_delta: float) -> void:
	# Force balls to completely stop when moving extremely slowly
	if linear_velocity.length() < 0.015 and linear_velocity.length() > 0.0:
		linear_velocity = Vector3.ZERO
		angular_velocity = Vector3.ZERO
