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
	match request.item_id:
		# ItemRegistry.IDs.GroundRod:
		# 	node = load("res://objects/ground_rod/ground_rod.tscn").instantiate() as Node3D
		# 	node.position = request.glob_pos
		_:
			assert(false, str("Object Manager has no objects mapped to ", ItemRegistry.IDs.keys()[request.item_id]))

	return node

func add_object(request: ObjectSpawnRequest):
	assert(multiplayer.is_server())
	spawner.spawn(request.encode())

func remove_object(object_name: String):
	assert(multiplayer.is_server())
	if not objects.has_node(object_name):
		assert(false, str("Attempted to remove object ", name, " when it did nto exist"))

	objects.get_node(object_name).queue_free()

class ObjectSpawnRequest extends RefCounted:
	var item_id: ItemRegistry.IDs
	var glob_pos: Vector3

	func _init(id: ItemRegistry.IDs, g_p: Vector3) -> void:
		item_id = id
		glob_pos = g_p

	func _to_string() -> String:
		return str(
			"Item ", ItemRegistry.IDs.keys()[item_id], "\n" +
			"Position: ", glob_pos
		)

	func encode() -> PackedByteArray:
		var bytes: PackedByteArray = PackedByteArray()
		bytes.resize(17)
		bytes.encode_u8(0, item_id)
		bytes.encode_float(1, glob_pos.x)
		bytes.encode_float(5, glob_pos.y)
		bytes.encode_float(9, glob_pos.z)

		return bytes

	static func decode(bytes: PackedByteArray) -> ObjectSpawnRequest:

		var id: ItemRegistry.IDs = bytes.decode_u8(0) as ItemRegistry.IDs
		var x := bytes.decode_float(1)
		var y := bytes.decode_float(5)
		var z := bytes.decode_float(9)

		return ObjectSpawnRequest.new(id, Vector3(x, y, z))
