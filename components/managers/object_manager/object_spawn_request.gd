class_name ObjectSpawnRequest extends Node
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
