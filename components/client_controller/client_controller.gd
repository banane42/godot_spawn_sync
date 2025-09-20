class_name ClientController extends Node

signal server_action_just_pressed(action: String)
signal server_action_just_released(action: String)

signal local_action_just_pressed(action: String)
signal local_action_just_released(action: String)

@export var syncronizer: MultiplayerSynchronizer
@export var is_jumping := false
@export var is_interacting := false
@export var is_primary_action := false
@export var is_secondary_action := false
@export var input_direction := Vector2()

@export var mouse_motion := Vector2()
var previous_mouse_motion := Vector2()

var peer_id: int = -1

func _ready() -> void:
	# Syncs visibility to just the server,
	# Only the server needs to know about the player's input
	# public_visibility = false
	# set_visibility_for(1, true)
	syncronizer.add_visibility_filter(func(peer: int):
		return peer == 1 or peer == multiplayer.get_unique_id()
	)

	var is_client = multiplayer.get_unique_id() == get_multiplayer_authority()
	set_process(is_client)
	set_physics_process(is_client)
	set_process_input(is_client)

	if is_client:
		MultiplayerManager.client_manager.local_client_controller = self

func _input(event: InputEvent):
	if event is InputEventMouseMotion:
		previous_mouse_motion = event.relative

func _physics_process(_delta: float):
	input_direction = Input.get_vector("move_right", "move_left", "move_backward", "move_forward")

	if mouse_motion.distance_to(previous_mouse_motion) > 0.0:
		mouse_motion = previous_mouse_motion
	else:
		previous_mouse_motion = Vector2.ZERO
		mouse_motion = Vector2.ZERO

	is_jumping = Input.is_action_pressed("jump")
	is_interacting = Input.is_action_pressed("interact")
	is_primary_action = Input.is_action_pressed("primary_action")
	is_secondary_action = Input.is_action_pressed("secondary_action")

	if Input.is_action_just_pressed("escape"):
		local_action_just_pressed.emit("escape")
		notify_action_just_pressed.rpc_id(1, "escape")

	if Input.is_action_just_released("escape"):
		local_action_just_released.emit("escape")
		notify_action_just_released.rpc_id(1, "escape")

@rpc("authority", "call_local", "unreliable")
func notify_action_just_pressed(action: String):
	assert(multiplayer.is_server())
	server_action_just_pressed.emit(action)

@rpc("authority", "call_local", "unreliable")
func notify_action_just_released(action: String):
	assert(multiplayer.is_server())
	server_action_just_released.emit(action)