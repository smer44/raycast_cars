extends RayCast3D
class_name RayCastWheel

@export var car_body : RayCastCar
@export var spring_strength := 100.0
@export var spring_damping := 2.0
#better to give dist to the center of a wheel and then wheel radius
@export var center_dist := 0.5
@export var radius := 0.5
@export var over_extend := 0.5
@export var is_motor := false
@export var accel_curve :Curve
@export var max_speed := 60

@export var friction_koef := 1.0
@export var drift_friction_koef := 5.0
@export var turn_speed := 2.0
@export var turn_max_degrees := 25.0
@export var is_rotating := true 

#@export var rolling_friction := 20.0


#get wheel visuals
@onready var wheel_visuals : Node3D = get_child(0)#
var is_grounded : bool
var contact : Vector3
var spring_len : float
var offset : float


func _physics_process(delta: float) -> void:
	_rotation_input_in_physicks_process(delta)
	update_grounded()
	update_suspension()
	update_acceleration()
	
func _rotation_input_in_physicks_process(delta : float):
	if not is_rotating:
		return 
	
	var turn_input := 0.0
	var turn_step := turn_speed
	var turn_max_rad := deg_to_rad(turn_max_degrees)
	if Input.is_key_pressed(KEY_A):
		turn_input += turn_step
	if Input.is_key_pressed(KEY_D):	
		turn_input -= turn_step
	
	if (turn_input == 0.0):
		rotation.y = move_toward(rotation.y,0, turn_speed*delta)
	else:
		rotation.y = clampf(rotation.y + turn_input*delta, -turn_max_rad, turn_max_rad)
	

		


func update_acceleration():
	if not is_grounded:
		return
	var acceleration := car_body.current_acc
	var car_global_velocity:= car_body.linear_velocity
	
	var forward_dir := global_basis.z			
	var sideways_dir := - global_basis.x
	#var tire_vel := car_body._get_point_velocity(wheel_visuals.global_position)
	
	var force_apply_point := wheel_visuals.global_position
	var force_apply_offset := force_apply_point - car_body.global_position
	#forward_dir.y = 0
	#forward_dir = forward_dir.normalized()	
	#car velocity projected on wheel's forward dir gives wheel_velocity regarding ground
	#var wheel_velocity := car_global_velocity.project(forward_dir)
	
	#var wheel_forward_velocity_length := car_global_velocity.dot(forward_dir.normalized()) # length of first vector in the direction of the second vector.
	var tire_vel := car_body._get_point_velocity(wheel_visuals.global_position)
	
	var wheel_forward_velocity_length := forward_dir.dot(tire_vel)
	
	var rolling_friction_power := -friction_koef * wheel_forward_velocity_length
	var all_force := rolling_friction_power
	#var vel := forward_dir.dot(linear_velocity)
	#var contact := wheel.global_position 
	

	#var speed_ratio = wheel
	
	if is_motor and acceleration != 0.0 and is_colliding():		
		all_force += acceleration
		DebugDraw3D.draw_arrow_ray(global_position,forward_dir * (acceleration/car_body.mass), 2.5,Color.RED, 0.1  )
	
	var all_force_vector := all_force*forward_dir

	
	
	DebugDraw3D.draw_arrow_ray(global_position,forward_dir * (rolling_friction_power/car_body.mass), 2.5,Color.GREEN_YELLOW, 0.1  )
	
	

	var wheel_right_velocity_length := sideways_dir.dot(tire_vel)
	var drift_friction_power := -drift_friction_koef *  wheel_right_velocity_length
	all_force_vector +=  drift_friction_power * sideways_dir
	
	DebugDraw3D.draw_arrow_ray(global_position,sideways_dir * (drift_friction_power/car_body.mass), 2.5,Color.SEA_GREEN, 0.1  )
	
	car_body.apply_force(all_force_vector, force_apply_offset)
	
	
func update_grounded():
	if is_colliding():
		var dist_with_wheel := center_dist + radius
		contact = get_collision_point()
		#var spring_up_dir := global_transform.basis.y
		spring_len = global_position.distance_to(contact)
		offset = dist_with_wheel - spring_len
		is_grounded = offset > 0
	else: 
		is_grounded = false
	#print("is_grounded :" , is_grounded, "offset :" , offset)
		
	

	
func update_suspension():

	if  not is_grounded:
		return 
		
	wheel_visuals.position.y = -spring_len + radius
	
	var spring_forse := spring_strength * offset
	var spring_up_dir := global_transform.basis.y
	
	var world_vel := car_body._get_point_velocity(contact)
	var relative_vel := spring_up_dir.dot(world_vel)
	var spring_damp_force := spring_damping * relative_vel
	
	var force_vector := (spring_forse- spring_damp_force) * spring_up_dir
	var force_apply_point := wheel_visuals.global_position
	var force_apply_offset := force_apply_point - car_body.global_position
	car_body.apply_force(force_vector,force_apply_offset)
	DebugDraw3D.draw_arrow_ray(force_apply_point,0.2*force_vector/car_body.mass, 2.5,Color.BLUE, 0.1 )
	
