extends Camera3D
@export var move_speed: float = 5.0
@export var mouse_sensitivity: float = 0.002
@export var pivot: Node3D = null

var yaw: float = 0.0
var pitch: float = 0.0

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	yaw = rotation.y
	
	if pivot:
		pitch = pivot.rotation.x
	else:
		pitch = rotation.x
		
		
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		yaw   -= event.relative.x * mouse_sensitivity
		pitch -= event.relative.y * mouse_sensitivity
		#pitch = clamp(pitch, deg_to_rad(-89), deg_to_rad(89))


func _physics_process(delta: float) -> void:
	rotation.x = pitch
	if pivot:
		#pivot.global_transform.basis = initial_global_rotation
		#pivot.global_transform.rotated(Vector3.UP,yaw)
		#this destroys global_transform.
		pivot.global_rotation.y = yaw 
		pivot.global_rotation.z = 0.0 		
		pivot.global_rotation.x = 0.0 		
	else:
		rotation.y = yaw
		rotation.z = 0.0 						
	# Read 2D axis from Input Map (ui_left/right, ui_up/down)
	var axis := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if axis == Vector2.ZERO:
		return

	# Build movement in local space:
	# - X is right (+x)
	# - Forward in Godot is -Z, so use -axis.y
	var local_move := Vector3(axis.x, 0.0, axis.y)

	# Convert to world direction based on current orientation
	var world_dir := (transform.basis * local_move).normalized()

	# Move by updating the position/transform (no physics, no collisions)
	global_position += world_dir * move_speed * delta
