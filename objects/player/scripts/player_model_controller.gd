class_name PlayerModelController extends Node3D

@export var player_controller: PlayerController
@export var item_mount: Node3D
@export var headgear_mount: Node3D
@export var inventory: InventoryComponent

func _ready() -> void:
	if player_controller.peer_id == multiplayer.get_unique_id():
		for child in headgear_mount.get_children():
			child = child as Node3D
			child.hide()

func _on_inventory_component_edited() -> void:
	_configure_item_model()

func _configure_item_model():
	for child in item_mount.get_children():
		child.queue_free()

	if inventory.items.is_empty():
		return

	var item = inventory.peek_item(0)
	var item_model = item.world_model
	if item_model:
		var model: Node3D = item_model.instantiate()

		if model is PlaceholderObject:
			model = model as PlaceholderObject
			model.set_text(item.name)

		if item.extras["rotation"]:
			model.rotation_degrees = item.extras["rotation"]

		if item.extras["scale"]:
			model.scale = item.extras["scale"]

		item_mount.add_child(model)

func toggle_item_visibility(vis: bool):
	item_mount.visible = vis

func primary_action_firing():
	var item = inventory.peek_item(0)
	#TODO Set up items correctly
	# if not item or item.id != ItemRegistry.IDs.Hammer:
	# 	return

	# var hammer: SledgeHammer = item_mount.get_child(0)
	# hammer.swing()
