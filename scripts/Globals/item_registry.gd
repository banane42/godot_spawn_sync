extends Node

enum IDs {
	SimpleGun,
	Ball
}

func get_item(id: IDs) -> ItemData:
	match id:
		IDs.SimpleGun:
			return load("uid://b4nripfkmvcm4")
		_:
			assert(false, str("No Item Resouce registered to id ", IDs.keys()[id]))
			return null
