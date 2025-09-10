extends MultiplayerSynchronizer

@export var is_jumping := false
@export var is_interacting := false
@export var input_direction := Vector2()

@export var mouse_motion := Vector2()
var previous_mouse_motion := Vector2()

@export var camera: Camera3D
@onready var player: PlayerController = get_parent()

#Only runs if local client
func _ready():
	# Syncs visibility to just the server,
	# Only the server needs to know about the player's input
	public_visibility = false
	set_visibility_for(1, true)

	if get_multiplayer_authority() == multiplayer.get_unique_id():
		camera.make_current()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		set_process(false)
		set_physics_process(false)
		set_process_input(false)

func _input(event: InputEvent):
	if event is InputEventMouseMotion:
		previous_mouse_motion = event.relative

func _physics_process(_delta: float):
	input_direction = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")

	if mouse_motion.distance_to(previous_mouse_motion) > 0.0:
		mouse_motion = previous_mouse_motion
	else:
		previous_mouse_motion = Vector2.ZERO
		mouse_motion = Vector2.ZERO

	is_jumping = Input.is_action_pressed("jump")
	is_interacting = Input.is_action_pressed("interact")