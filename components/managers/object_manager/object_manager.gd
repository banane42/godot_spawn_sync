class_name ObjectManager extends Node3D

@export var spawner: MultiplayerSpawner
@export var objects: Node3D

func _enter_tree() -> void:
	spawner.spawn_function = _spawn_object

func _ready() -> void:
	LevelManager.configure_object_manager(self)

func _exit_tree() -> void:
	LevelManager.deconfigure_object_manager()

func _spawn_object(bytes: PackedByteArray) -> Node:
	var request = ObjectSpawnRequest.decode(bytes)
	var node: Node
	# TODO There is duplication of code here with item registry. Should those be consolidated
	# Or should these remain seperate?
	match request.item_id:
		# ItemRegistry.IDs.GroundRod:
		# 	node = load("res://objects/ground_rod/ground_rod.tscn").instantiate() as Node3D
		# 	node.position = request.glob_pos
		ItemRegistry.IDs.Ball:
			node = load("uid://c52w2xdlg0ipf").instantiate() as Node3D
		_:
			assert(false, str("Object Manager has no objects mapped to ", ItemRegistry.IDs.keys()[request.item_id]))

	node.position = request.glob_pos
	return node

func add_object(request: ObjectSpawnRequest):
	assert(multiplayer.is_server())
	spawner.spawn(request.encode())

func remove_object(object_name: String):
	assert(multiplayer.is_server())
	if not objects.has_node(object_name):
		assert(false, str("Attempted to remove object ", name, " when it did nto exist"))

	objects.get_node(object_name).queue_free()
