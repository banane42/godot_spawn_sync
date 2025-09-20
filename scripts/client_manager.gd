class_name ClientManager extends Node

signal client_removed(peer_id: int)

#@export var client_spawner: MultiplayerSpawner
@export var clients: Node
@export var client_occupy_dict: Dictionary = {} # peer_id : ClientOccupierData

var client_controller_res: Resource
var local_client_controller: ClientController

# func _enter_tree() -> void:
	#client_spawner.spawn_function = _client_spawn_func

func _ready() -> void:
	MultiplayerManager.configure_client_manager(self)
	#client_controller_res = load(client_spawner.get_spawnable_scene(0))
	client_controller_res = preload("uid://ugn7ji3jcq4q") # ClientController

func _exit_tree() -> void:
	MultiplayerManager.deconfigure_client_manager()

func add_client(peer_id: int):
	assert(multiplayer.is_server())

	Utils.mprint(str("Adding Client: ", peer_id))
	# var client = client_spawner.spawn(peer_id)
	var client = _spawn_client(peer_id)
	if peer_id != 1:
		_spawn_client.rpc_id(peer_id, peer_id)
	client_occupy_dict[peer_id] = ClientOccupierData.new(client)

func remove_client(peer_id: int):
	assert(multiplayer.is_server())

	Utils.mprint(str("Removing client: ", peer_id))
	if not clients.has_node(str(peer_id)):
		@warning_ignore("assert_always_false")
		assert(true == false, "Attempted to remove a client that did not exist")
		return

	client_occupy_dict.erase(peer_id)
	client_removed.emit(peer_id)
	clients.get_node(str(peer_id)).queue_free()

# func _client_spawn_func(peer_id: int):
# 	Utils.mprint(str("Spawning Client: ", peer_id))
# 	var client: ClientController = client_controller_res.instantiate()
# 	client.peer_id = peer_id
# 	client.name = str(peer_id)
# 	client.set_multiplayer_authority(peer_id)

# 	return client

@rpc("authority", "call_local", "reliable")
func _spawn_client(peer_id: int) -> ClientController:
	Utils.mprint(str("Spawning client ", peer_id))
	var client: ClientController = client_controller_res.instantiate()
	client.peer_id = peer_id
	client.name = str(peer_id)
	client.set_multiplayer_authority(peer_id)
	clients.add_child(client)
	return client

func request_client_occupation(peer_id: int, occupier: ClientOccupier):
	#Should only be called on server
	assert(multiplayer.is_server())

	var cod: ClientOccupierData = client_occupy_dict.get(peer_id)

	assert(cod, "Requested Client did not exist\nPlayer id: %s" % [peer_id])

	# Checks if there is a current occupier
	# If so, notify it has been pushed
	if not cod.occupier_queue.is_empty():
		var current_occupier: ClientOccupier = cod.occupier_queue.front()
		current_occupier.push_occupier(peer_id)

	# Add requesting occupier to front of queue
	cod.occupier_queue.push_front(occupier)
	occupier.notify_active(peer_id, cod.controller)

func relinquish_client_occupation(peer_id: int, occupier: ClientOccupier):
	#Should only be called on server
	assert(multiplayer.is_server())

	var cod: ClientOccupierData = client_occupy_dict.get(peer_id)

	var index = cod.occupier_queue.find(occupier)
	if index < 0:
		printerr("Relinqueshing control for unregistered occupier\nPeer: %s\nOccupier: %s" % [peer_id, occupier])
		return
	if index == 0:
		# Occupier is the currently active occupier
		var popped_occ: ClientOccupier = cod.occupier_queue.pop_front()
		popped_occ.notify_relinquished(peer_id)

		#Notify next in line that it is now active (if there is one)
		if not cod.occupier_queue.is_empty():
			var front: ClientOccupier = cod.occupier_queue.front()
			front.notify_active(peer_id, cod.controller)
	else:
		# Occupier not in front of list, dont need to notify. Another one is currently active
		var remove_occ = cod.occupier_queue[index]
		remove_occ.notify_relinquished(peer_id)

func is_occupier_active(peer_id: int, occupier: ClientOccupier) -> bool:
	assert(multiplayer.is_server())

	var cod: ClientOccupierData = client_occupy_dict.get(peer_id)
	assert(cod, "Requested Client did not exist\nPlayer id: %s" % [peer_id])

	# If queue is empty, return false
	if cod.occupier_queue.is_empty():
		return false

	return cod.occupier_queue.front() == occupier

class ClientOccupierData extends Object:
	var controller: ClientController
	var occupier_queue: Array[ClientOccupier] = []

	func _init(c: ClientController) -> void:
		controller = c
