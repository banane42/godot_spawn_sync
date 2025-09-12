class_name InventoryComponent extends Node

signal edited()
signal inventory_full()
signal destination_full()

@export var max_items: int = 0
@export var items: Array[ItemData] = []

func _ready() -> void:
	_request_syncronization.rpc_id(1)

@rpc("reliable", "call_local", "any_peer")
func _request_syncronization():
	var item_objects = items.map(func(item_obj):
		return {
			"id": item_obj.id,
			"extras": item_obj.extras
		}
	)
	_syncronize.rpc_id(multiplayer.get_remote_sender_id(), item_objects)

@rpc("any_peer", "call_local", "reliable")
# ids must be Array[ItemRegistry.IDs]
# item_objects must be Array[Dictionary]
func _syncronize(item_objects):
	items.clear()
	for i in item_objects:
		add_item(i["id"], i["extras"])

	edited.emit() # needs to be here in case ids is empty

@rpc("reliable", "call_local", "any_peer")
func add_item(id: ItemRegistry.IDs, extras: Dictionary[String, Variant]):
	Utils.mprint(str("Adding item\n", id, "\n", extras))

	if not can_add_item():
		inventory_full.emit()
		return

	var item = ItemRegistry.get_item(id)
	item.extras = extras

	items.append(item)

	edited.emit()

@rpc("reliable", "call_local", "any_peer")
func remove_item(index: int):
	items.remove_at(index)
	edited.emit()

@rpc("reliable", "call_local", "any_peer")
func transfer_item(index: int, destination_path: NodePath):
	var destination = get_node(destination_path)

	assert(destination is InventoryComponent)
	destination = destination as InventoryComponent

	var item = peek_item(index)

	if not item or not destination.can_add_item():
		destination_full.emit()
		return

	destination.add_item(item.id)

	remove_item(index)
	edited.emit()

func can_add_item() -> bool:
	return items.size() + 1 <= max_items

## Returns the item at the index or null if an item is not at that index
func peek_item(index: int) -> ItemData:
	if index < items.size():
		return items[index]
	return null
