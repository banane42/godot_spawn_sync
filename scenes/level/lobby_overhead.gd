extends Node3D

@export var player_manager: PlayerManager
@export var occupier: ClientOccupier
@export var ui: Control
@export var camera: Camera3D

func _ready() -> void:
	request_occupation.rpc_id(1)

func _on_spawn_button_pressed() -> void:
	player_manager.client_request_spawn.rpc_id(1)
	ui.hide()

func _on_client_occupier_active(_peer_id: int, cc: ClientController) -> void:
	if not cc:
		camera.make_current()

func _on_client_occupier_pushed(_peer_id:int) -> void:
	pass # Replace with function body.

func _on_client_occupier_relinquished(_peer_id:int) -> void:
	pass # Replace with function body.

# C -> S
@rpc("any_peer", "call_local", "reliable")
func request_occupation():
	MultiplayerManager.client_manager.request_client_occupation(multiplayer.get_remote_sender_id(), occupier)
