class_name Terminal extends Node3D

@export var camera_lerper: CameraLerper
@export var occupier: ClientOccupier
@export var ui: TerminalUI
@export var gui_ui: Gui3DComponent
@export var ball_spawn_point: Node3D
@export var ball_spawn_time: float = 5

var _client_controller: ClientController
var _current_ball_spawn_time: float = ball_spawn_time
var _terminal_gui_3d: TerminalGuiUI

func _ready() -> void:
	ui.hide()
	_terminal_gui_3d = gui_ui.ui_node as TerminalGuiUI
	set_process(multiplayer.is_server())

func _process(delta: float) -> void:
	_current_ball_spawn_time = min(_current_ball_spawn_time + delta, ball_spawn_time)
	if _current_ball_spawn_time < ball_spawn_time:
		sync_ball_spawn_time.rpc(_current_ball_spawn_time, ball_spawn_time)

func _on_server_action_just_pressed(action: String):
	match action:
		"escape":
			exit()

func _on_button_pressed() -> void:
	notify_server_pressed.rpc_id(1)

# ----------
# Interaction
# ----------
func _on_interaction_component_focused(peer_id: int) -> void:
	if _client_controller:
		ClientSignals.send_ui_text.rpc_id(peer_id, "Occupied")
	else:
		ClientSignals.send_ui_text.rpc_id(peer_id, "Interact")

func _on_interaction_component_interacted(peer_id:int, interaction_type: InteractionComponent.Type, _cast_result:Dictionary) -> void:
	if _client_controller or interaction_type != InteractionComponent.Type.Interact:
		return
	
	MultiplayerManager.client_manager.request_client_occupation(peer_id, occupier)

func _on_interaction_component_unfocused(peer_id: int) -> void:
	ClientSignals.send_ui_text.rpc_id(peer_id, "")

# ----------
# Occupation
# ----------
func _on_client_occupier_active(peer_id:int, cc:ClientController) -> void:
	if multiplayer.is_server():
		_client_controller = cc
		_client_controller.server_action_just_pressed.connect(_on_server_action_just_pressed)

	if peer_id == multiplayer.get_unique_id():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var player = LevelManager.player_manager.find_player(peer_id)
		camera_lerper.lerp_camera(player.camera.global_position, player.camera.global_rotation)
		ui.show()

func _on_client_occupier_pushed(peer_id:int) -> void:
	if multiplayer.is_server():
		_client_controller.server_action_just_pressed.disconnect(_on_server_action_just_pressed)
		_client_controller = null

	if peer_id == multiplayer.get_unique_id():
		ui.hide()

func _on_client_occupier_relinquished(peer_id:int) -> void:
	if multiplayer.is_server():
		_client_controller.server_action_just_pressed.disconnect(_on_server_action_just_pressed)
		_client_controller = null

	if peer_id == multiplayer.get_unique_id():
		ui.hide()

# ---------- 
# RPC
# ----------
@rpc("any_peer", "call_local", "reliable")
func exit():
	assert(multiplayer.is_server())
	MultiplayerManager.client_manager.relinquish_client_occupation(_client_controller.peer_id, occupier)

@rpc("authority", "call_local", "unreliable")
func sync_ball_spawn_time(current_val: float, max_val: float):
	_terminal_gui_3d.update_progress_bar(current_val, max_val)

# C -> S
@rpc("any_peer", "call_local", "reliable")
func notify_server_pressed():
	assert(multiplayer.is_server())
	if _current_ball_spawn_time < ball_spawn_time:
		return
	
	_current_ball_spawn_time = 0
	LevelManager.object_manager.add_object(ObjectSpawnRequest.new(ItemRegistry.IDs.Ball, ball_spawn_point.global_position))
