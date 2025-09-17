class_name Terminal extends Node3D

@export var camera_lerper: CameraLerper
@export var occupier: ClientOccupier
@export var ui: TerminalUI

var _client_controller: ClientController

func _ready() -> void:
	ui.hide()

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

# C -> S
@rpc("any_peer", "call_local", "reliable")
func notify_server_pressed():
	assert(multiplayer.is_server())