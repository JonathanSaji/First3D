extends CharacterBody3D

var SPEED = 5.0
const JUMP_VELOCITY = 4.5
const MOUSE_SENSITIVITY = 0.003

@onready var camera3d: Camera3D = $Camera3D
@onready var camera1d: Camera3D = $Camera1D
@onready var anim_player = $UAL1_Standard/AnimationPlayer

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	setBlend()
	anim_player.play("Idle")

func _unhandled_input(event):
	# Mouse look
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera3d.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
		camera3d.rotation.x = clamp(camera3d.rotation.x, -PI/4, PI/4)
		
		camera1d.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
		camera1d.rotation.x = clamp(camera1d.rotation.x, -PI/4, PI/4)
	
	# Release / recapture mouse
	if event.is_action_pressed("ui_cancel"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta):
	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
		playAnim("Jump_Start")

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# Run
	if Input.is_action_just_pressed("run") and is_on_floor():
		SPEED *= 2
		
	if Input.is_action_just_released("run"):
		SPEED = 5.0

	# Movement direction relative to where player is facing
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if(is_on_floor()):
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
			if(SPEED == 5):
				playAnim("Walk")
			else:
				playAnim("Sprint")
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
			playAnim("Idle")
	move_and_slide()

func playAnim(name):
	if anim_player.current_animation != name:
		anim_player.play(name)
		
func setBlend():
	#Walk - Idle
	anim_player.set_blend_time("Idle", "Walk", 0.2)  
	anim_player.set_blend_time("Walk", "Idle",0.3)
	
	#Jump
	BlendAnimWithNormal("Jump_Start")
	
	#Sprint
	BlendAnimWithNormal("Sprint")
	
func BlendAnimWithNormal(name):
	anim_player.set_blend_time(name, "Idle", 0.2)  
	anim_player.set_blend_time("Idle", name,0.3)
	anim_player.set_blend_time(name, "Walk", 0.2)  
	anim_player.set_blend_time("Walk", name,0.3)
	
	
	
	
	
