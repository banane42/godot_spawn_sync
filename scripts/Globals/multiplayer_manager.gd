extends Node

const PORT := 42069

# Only set this via the configure_client_manager
# Acts as a Singleton
var client_manager: ClientManager

func configure_for_host():
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT)
	multiplayer.multiplayer_peer = peer

	multiplayer.peer_connected.connect(_peer_connected)
	multiplayer.peer_disconnected.connect(_peer_disconnected)

	#Check if the server is a dedicated one, if not, we are
	#doing a HostClient server. Add a player so the host can play
	if not OS.has_feature("dedicated_server"):
		client_manager.add_client(1)

func configure_for_client(ip: String = "127.0.0.1"):
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(ip, PORT)
	multiplayer.multiplayer_peer = peer

func clear_configuration():
	if multiplayer.peer_connected.is_connected(_peer_connected):
		multiplayer.peer_connected.disconnect(_peer_connected)

	if multiplayer.peer_connected.is_connected(_peer_disconnected):
		multiplayer.peer_connected.disconnect(_peer_disconnected)

	multiplayer.multiplayer_peer = null

func configure_client_manager(cm: ClientManager):
	assert(client_manager == null, "Attempting to set client_manager singleton after it was already set")
	client_manager = cm

func deconfigure_client_manager():
	client_manager = null

func _peer_connected(peer_id: int):
	client_manager.add_client(peer_id)

func _peer_disconnected(peer_id: int):
	client_manager.remove_client(peer_id)
