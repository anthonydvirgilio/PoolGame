extends RigidBody3D

@export var move_speed: float = 1.5
@export var rotate_speed: float = 1.8
@export var charge_rate: float = 12.0
@export var max_strike_force: float = 18.0 # Realistic upper limit for ~0.55kg cue
@export var hover_height: float = 0.85     # Set this to match your table's ball height

var current_force: float = 0.0
var is_charging: bool = false
var is_striking: bool = false

func _ready() -> void:
	gravity_scale = 0.0
	continuous_cd = true
	global_position.y = hover_height

func _physics_process(delta: float) -> void:
	if is_striking:
		# Stop the cue stick's forward stroke once it slows down after hitting the ball
		if linear_velocity.length() < 0.15:
			stop_stroke()
		return

	# Keep the cue hovering at the proper height and level while aiming
	global_position.y = hover_height
	rotation.x = 0.0
	rotation.z = 0.0

	handle_movement(delta)
	handle_rotation(delta)
	handle_charging(delta)

func handle_movement(delta: float) -> void:
	# WASD moves the cue around the table on the X/Z plane
	var move_dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): move_dir.z -= 1.0
	if Input.is_key_pressed(KEY_S): move_dir.z += 1.0
	if Input.is_key_pressed(KEY_A): move_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D): move_dir.x += 1.0

	if move_dir != Vector3.ZERO:
		global_position += move_dir.normalized() * move_speed * delta

func handle_rotation(delta: float) -> void:
	# Arrow keys change the angle of the cue
	var yaw := 0.0
	if Input.is_key_pressed(KEY_LEFT): yaw += 1.0
	if Input.is_key_pressed(KEY_RIGHT): yaw -= 1.0
	rotate_y(yaw * rotate_speed * delta)

	# Optional: Up/Down arrows for slight vertical tilt if desired
	var pitch := 0.0
	if Input.is_key_pressed(KEY_UP): pitch += 0.5
	if Input.is_key_pressed(KEY_DOWN): pitch -= 0.5
	rotation.x = clamp(rotation.x + pitch * rotate_speed * delta, -0.25, 0.0)

func handle_charging(delta: float) -> void:
	# Hold Spacebar to build up strike force up to max_strike_force
	if Input.is_key_pressed(KEY_SPACE):
		is_charging = true
		current_force = clamp(current_force + charge_rate * delta, 0.0, max_strike_force)
	elif is_charging:
		strike()

func strike() -> void:
	is_charging = false
	is_striking = true
	
	# Launch the RigidBody3D cue forward along its -Z axis so the physics engine handles the collision
	var forward_dir: Vector3 = -global_transform.basis.z.normalized()
	apply_central_impulse(forward_dir * current_force)
	current_force = 0.0

func stop_stroke() -> void:
	is_striking = false
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
