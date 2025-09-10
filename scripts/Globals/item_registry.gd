extends Node

enum IDs {
	GroundRod,
	GroundWire,
	Hammer,
	GeneratorPowerCable,
	GeneratorGroundHead,
	GeneratorPowerConnectionHead
}

func get_item(id: IDs) -> ItemData:
	match id:
		IDs.GroundRod:
			return load("res://components/inventory_component/items (res)/grounding_rod.tres")
		IDs.GroundWire:
			return load("res://components/inventory_component/items (res)/ground_wire.tres")
		IDs.Hammer:
			return load("res://components/inventory_component/items (res)/sledge_hammer.tres")
		IDs.GeneratorPowerCable:
			return load("res://components/inventory_component/items (res)/generator_power_cable.tres")
		IDs.GeneratorGroundHead:
			return load("res://components/inventory_component/items (res)/ground_cable_head.tres")
		IDs.GeneratorPowerConnectionHead:
			return load("uid://dt41kpi0ldf6l")
		_:
			assert(false, str("No Item Resouce registered to id ", IDs.keys()[id]))
			return null
