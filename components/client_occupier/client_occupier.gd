class_name ClientOccupier extends Node

signal active(peer_id: int, cc: ClientController)
signal pushed(peer_id: int)
signal relinquished(peer_id: int)

var _is_client_version_ready = false

func _ready() -> void:
	if not multiplayer.is_server():
		_server_notified_ready.rpc_id(1, multiplayer.get_unique_id())

# Ready Sync Ack process
# Client -> Server rpc
@rpc("reliable", "call_local", "any_peer")
func _server_notified_ready(peer_id: int):
	_is_client_version_ready = true
	var is_active = MultiplayerManager.client_manager.is_occupier_active(peer_id, self)

	if is_active:
		notify_client_active.rpc_id(peer_id)

# Request control
func request_control(peer_id: int) -> void:
	assert(multiplayer.is_server())
	MultiplayerManager.client_manager.request_client_occupation(peer_id, self)

# Notify Active
func notify_active(peer_id: int, cc: ClientController):
	assert(multiplayer.is_server())
	active.emit(peer_id, cc)

	# Notify client to emit sigal
	if _is_client_version_ready and peer_id != 1:
		notify_client_active.rpc_id(peer_id)

# Server -> Client rpc
@rpc("reliable", "call_local")
func notify_client_active():
	active.emit(multiplayer.get_unique_id(), null)

# Notify Pushed
func push_occupier(peer_id: int):
	assert(multiplayer.is_server())
	pushed.emit(peer_id)

	# Notify client to emit sigal
	if _is_client_version_ready and peer_id != 1:
		notify_client_pushed.rpc_id(peer_id)

# Server -> Client rpc
@rpc("reliable", "call_local")
func notify_client_pushed():
	pushed.emit(multiplayer.get_unique_id())

# Relinquish Control
func relinquish_control(peer_id: int):
	assert(multiplayer.is_server())
	MultiplayerManager.client_manager.relinquish_client_occupation(peer_id, self)

# Notify Relinquish
func notify_relinquished(peer_id: int):
	assert(multiplayer.is_server())
	relinquished.emit(peer_id)

	# Notify client to emit sigal
	if _is_client_version_ready and peer_id != 1:
		notify_client_relinquished.rpc_id(peer_id)

# Server -> Client rpc
@rpc("reliable", "call_local")
func notify_client_relinquished():
	relinquished.emit(multiplayer.get_unique_id())
