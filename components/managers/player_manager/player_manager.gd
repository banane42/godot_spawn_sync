class_name PlayerManager extends Node3D

const SPAWN_RANDOM := 5.0

@export var player_spawner: MultiplayerSpawner
@export var players: Node3D

var player_res: Resource

func _enter_tree() -> void:
	player_spawner.spawn_function = _spawn_player

func _ready() -> void:
	LevelManager.configure_player_manager(self)
	player_res = load(player_spawner.get_spawnable_scene(0))
	MultiplayerManager.client_manager.client_removed.connect(remove_player)

func _exit_tree() -> void:
	LevelManager.deconfigure_player_manager()

func add_player(peer_id: int):
	Utils.mprint(str("Adding player for: ", peer_id))
	if players.has_node(str(peer_id)):
		printerr("Attempting to add player for one that already exists!")
		return

	player_spawner.spawn(peer_id)

func remove_player(peer_id: int):
	Utils.mprint(str("Removing player for: ", peer_id))

	if not players.has_node(str(peer_id)):
		assert(false, "Attempted to remove a player that did not exist")
		return

	players.get_node(str(peer_id)).queue_free()

func _spawn_player(peer_id: int) -> Node:
	var player: PlayerController = player_res.instantiate()
	player.peer_id = peer_id
	player.name = str(peer_id)

	var pos = Vector2.from_angle(randf() * 2 * PI)
	player.position = Vector3(
		pos.x * SPAWN_RANDOM * randf(),
		0,
		pos.y * SPAWN_RANDOM * randf()
	)

	return player

func find_player(peer_id: int) -> PlayerController:
	return players.get_node(str(peer_id)) as PlayerController

@rpc("reliable", "any_peer", "call_local")
func client_request_spawn():
	add_player(multiplayer.get_remote_sender_id())
