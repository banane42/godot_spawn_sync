extends Node

func mprint(message: String):
	var id_str: String = ""
	if multiplayer.has_multiplayer_peer():
		id_str = str(multiplayer.get_unique_id())
	else:
		id_str = "null"
	
	print("[net_id: %s] : %s" % [id_str, message])

enum CollisionLayers {
	World = 1 << 0,
	Ground = 1 << 1,
	Interaction = 1 << 2
}