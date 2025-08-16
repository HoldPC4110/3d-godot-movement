extends CharacterBody3D

@export var max_speed := 9.0
@export var air_speed := 2.0
@export var jump_velocity := 8
@export var mouse_sensitivity := 0.004
@export var gravity := 25
@export var acceleration := 96
@export var decceleration := 35
@export var air_decceleration := 30
@export var tilt := 0.3
var right_dir: Vector3 = transform.basis.x.normalized()
var left_right_speed: float = velocity.dot(right_dir)
var forward_pressed = false
var back_pressed = false
var left_pressed = false
var right_pressed = false

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		$Camera3D.rotate_x(-event.relative.y * mouse_sensitivity)
		$Camera3D.rotation_degrees.x = clamp($Camera3D.rotation_degrees.x, -80, 80)

func _physics_process(delta):
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	var input_dir = Vector3.ZERO
	right_dir = transform.basis.x.normalized()
	left_right_speed = velocity.dot(right_dir)
	$Camera3D.rotation_degrees.z = -left_right_speed * tilt
	# Collect input
	if Input.is_action_pressed("move_forward"):
		input_dir -= transform.basis.z
		if forward_pressed == false and back_pressed == true and !is_on_floor():
			max_speed = air_speed
		if forward_pressed == false and back_pressed == false and left_pressed == false and right_pressed == false and !is_on_floor():
			max_speed = air_speed
		forward_pressed = true
	if Input.is_action_pressed("move_back"):
		input_dir += transform.basis.z
		if back_pressed == false and forward_pressed == true and !is_on_floor():
			max_speed = air_speed
		if forward_pressed == false and back_pressed == false and left_pressed == false and right_pressed == false and !is_on_floor():
			max_speed = air_speed
		back_pressed = true
	if Input.is_action_pressed("move_left"):
		input_dir -= transform.basis.x
		if left_pressed == false and right_pressed == true and !is_on_floor():
			max_speed = air_speed
		if forward_pressed == false and back_pressed == false and left_pressed == false and right_pressed == false and !is_on_floor():
			max_speed = air_speed
		left_pressed = true
	if Input.is_action_pressed("move_right"):
		input_dir += transform.basis.x
		if right_pressed == false and left_pressed == true and !is_on_floor():
			max_speed = air_speed
		if forward_pressed == false and back_pressed == false and left_pressed == false and right_pressed == false and !is_on_floor():
			max_speed = air_speed
		right_pressed = true
	
	if Input.is_action_just_released("move_forward"):
		forward_pressed = false
	if Input.is_action_just_released("move_back"):
		back_pressed = false
	if Input.is_action_just_released("move_left"):
		left_pressed = false
	if Input.is_action_just_released("move_right"):
		right_pressed = false

	input_dir = input_dir.normalized()

	if is_on_floor():
		max_speed = 8

	if input_dir != Vector3.ZERO:
		# Accelerate along input
		velocity.x += input_dir.x * acceleration * delta
		velocity.z += input_dir.z * acceleration * delta
		# Clamp horizontal speed
		var horizontal = Vector3(velocity.x, 0, velocity.z)
		if horizontal.length() > max_speed:
			horizontal = horizontal.normalized()
			velocity.x = horizontal.x * max_speed
			velocity.z = horizontal.z * max_speed
	elif is_on_floor():
		# Apply deceleration/friction for the floor
		var horizontal = Vector3(velocity.x, 0, velocity.z)
		var speed = horizontal.length()
		speed -= decceleration * delta
		speed = max(speed, 0)
		if horizontal != Vector3.ZERO:
			horizontal = horizontal.normalized() * speed
			velocity.x = horizontal.x
			velocity.z = horizontal.z
	elif !is_on_floor():
		# Apply deceleration/friction for the floor
		var horizontal = Vector3(velocity.x, 0, velocity.z)
		var speed = horizontal.length()
		speed -= air_decceleration * delta
		speed = max(speed, 0)
		if horizontal != Vector3.ZERO:
			horizontal = horizontal.normalized() * speed
			velocity.x = horizontal.x
			velocity.z = horizontal.z

	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		if Input.is_action_pressed("jump"):
			velocity.y = jump_velocity

	move_and_slide()
