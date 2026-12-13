extends Node3D
@export var max_power: float = 15.0
@export var charge_speed: float = 10.0
@export var aim_speed: float = 2.0
@export var cue_ball_spawn: Vector3 = Vector3(0, 0.5, 1.0) # Adjust to your table's head spot

@onready var cue_ball: RigidBody3D = $CueBall
@onready var cue_pivot: Node3D = $CuePivot
@onready var cue_stick: Node3D = $PoolStick
@onready var balls_container: Node3D = $Balls

var current_power: float = 0.0
var is_charging: bool = false
var can_shoot: bool = true
var cue_ball_scratched: bool = false

func _ready() -> void:
	cue_ball.global_position = cue_ball_spawn

func _process(delta: float) -> void:
	# Check if all balls have stopped moving
	if not can_shoot and are_all_balls_stopped():
		start_next_turn()
	
	if can_shoot:
		handle_aiming(delta)
		handle_shooting(delta)

func handle_aiming(delta: float) -> void:
	# Keep pivot centered on the cue ball
	cue_pivot.global_position = cue_ball.global_position
	
	# Rotate aim with Left/Right arrows or A/D
	var turn_input := Input.get_axis("ui_right", "ui_left")
	if Input.is_key_pressed(KEY_A): turn_input += 1.0
	if Input.is_key_pressed(KEY_D): turn_input -= 1.0
	
	cue_pivot.rotate_y(turn_input * aim_speed * delta)

func handle_shooting(delta: float) -> void:
	# Hold Spacebar to charge shot
	if Input.is_action_pressed("ui_accept") or Input.is_key_pressed(KEY_SPACE):
		is_charging = true
		current_power = clamp(current_power + charge_speed * delta, 0.0, max_power)
		# Pull stick back visually based on power
		cue_stick.position.z = (current_power / max_power) * 0.5
		
	# Release Spacebar to shoot
	elif is_charging:
		shoot()

func shoot() -> void:
	is_charging = false
	can_shoot = false
	cue_pivot.visible = false
	cue_stick.position.z = 0.0
	
	# Forward direction is -Z of the CuePivot
	var shoot_dir: Vector3 = -cue_pivot.global_transform.basis.z.normalized()
	cue_ball.apply_central_impulse(shoot_dir * current_power)
	current_power = 0.0

func are_all_balls_stopped() -> bool:
	if cue_ball.visible and cue_ball.linear_velocity.length() > 0.02:
		return false
	for ball in balls_container.get_children():
		if ball is RigidBody3D and ball.linear_velocity.length() > 0.02:
			return false
	return true

func start_next_turn() -> void:
	if cue_ball_scratched:
		respawn_cue_ball()
	
	cue_pivot.global_position = cue_ball.global_position
	cue_pivot.visible = true
	can_shoot = true

func handle_scratch() -> void:
	cue_ball_scratched = true
	cue_ball.visible = false
	cue_ball.freeze = true

func respawn_cue_ball() -> void:
	cue_ball_scratched = false
	cue_ball.global_position = cue_ball_spawn
	cue_ball.linear_velocity = Vector3.ZERO
	cue_ball.angular_velocity = Vector3.ZERO
	cue_ball.freeze = false
	cue_ball.visible = true
