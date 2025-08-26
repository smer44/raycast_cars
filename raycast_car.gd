extends RigidBody3D

class_name RayCastCar

@export var wheels : Array[RayCastWheel]
@export var acceleration := 600.0
@export var friction := 200.0
var current_acc := 0.0

func _input(ev):
	if Input.is_key_pressed(KEY_W):
		current_acc = acceleration
	elif Input.is_key_pressed(KEY_S):	
		current_acc = -acceleration
	else:
		current_acc = 0.0
		
		
		

	
		
func _get_point_velocity(point: Vector3) -> Vector3:
	return linear_velocity + angular_velocity.cross(point - global_position)
	
func _do_single_wheel_acceleration_old(wheel : RayCastWheel, acceleration : float):
	var forward_dir := wheel.global_basis.z			
	forward_dir.y = 0
	forward_dir = forward_dir.normalized()	
	
	var vel := forward_dir.dot(linear_velocity)
	var contact := wheel.wheel_visuals.global_position
	
	#var speed_ratio = wheel
	
	if wheel.is_motor and acceleration != 0.0 and wheel.is_colliding():

		
		var force_vector := forward_dir * acceleration
		var force_pos := contact - global_position
		
		apply_force(force_vector, force_pos)
		DebugDraw3D.draw_arrow_ray(contact,force_vector/mass, 2.5,Color.RED, 0.1  )
	linear_velocity -= linear_velocity* 0.001
	#should be done if a wheel touches a ground:
	#var friction_force_vector = -forward_dir*friction * signf(vel)
	#apply_force(friction_force_vector, contact)
	#DebugDraw3D.draw_arrow_ray(contact,friction_force_vector/mass, 2.5,Color.YELLOW_GREEN, 0.1  )
		
		
		

func _do_single_wheel_suspension_old(wheel : RayCastWheel):
	var spring_strength := wheel.spring_strength
	var spring_damping := wheel.spring_damping
	var wheel_center_dist := wheel.center_dist
	var wheel_radius := wheel.radius
	var wheel_over_extend := wheel.over_extend
	var wheel_visuals = wheel.wheel
	#var wheel_visuals = wheel.get_node("MeshInstance3D")
	
	if wheel.is_colliding():
		var dist_with_wheel := wheel_center_dist+wheel_radius
		var contact := wheel.get_collision_point()
		var spring_up_dir := wheel.global_transform.basis.y
		var spring_len := wheel.global_position.distance_to(contact)
		var offset := dist_with_wheel - spring_len
		if (offset > 0):
			wheel_visuals.position.y = -spring_len + wheel_radius
			
			var spring_forse := spring_strength * offset
			
			var world_vel := _get_point_velocity(contact)
			var relative_vel := spring_up_dir.dot(world_vel)
			var spring_damp_force := spring_damping * relative_vel
			
			var force_vector := (spring_forse- spring_damp_force) * spring_up_dir
			var force_applying := wheel.wheel_visuals.global_position
			var force_pos_offset := force_applying - global_position
			apply_force(force_vector,force_pos_offset)
			DebugDraw3D.draw_arrow_ray(force_applying,0.2*force_vector/mass, 2.5,Color.BLUE, 0.1 )
		 
	
