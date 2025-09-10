class_name InventoryComponent extends Node

signal edited()
signal inventory_full()
signal destination_full()

@export var max_items: int = 0
@export var items: Array[ItemData] = []

func _ready() -> void:
	if not multiplayer.is_server():
		_request_syncronization.rpc_id(1)

@rpc("reliable", "call_local", "any_peer")
func _request_syncronization():
	var item_ids = items.map(func(item):
		return item.id
	)
	_syncronize.rpc_id(multiplayer.get_remote_sender_id(), item_ids)

@rpc("reliable")
# ids must be Array[ItemRegistry.IDs]
func _syncronize(ids):
	items.clear()
	for id in ids:
		add_item(id)

	edited.emit() # needs to be here in case ids is empty

@rpc("reliable", "call_local", "any_peer")
func add_item(id: ItemRegistry.IDs, extras: Dictionary[String, Variant] = {}):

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
