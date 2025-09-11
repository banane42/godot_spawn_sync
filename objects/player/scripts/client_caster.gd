class_name PlayerClientCaster extends Node

@export var cast_component: InteractionCastComponent
@export var inventory: InventoryComponent
@export var model_controller: PlayerModelController

var _item_model_scene: PackedScene
var _item_model: Node3D

func _ready() -> void:
	process_mode = PROCESS_MODE_DISABLED

func _physics_process(_delta: float) -> void:
	var cast_result = cast_component.cast_query()
	_consume_cast_result(cast_result)

func _on_client_occupier_active(peer_id: int, _cc: ClientController) -> void:
	if peer_id == multiplayer.get_unique_id():
		process_mode = PROCESS_MODE_ALWAYS

func _on_client_occupier_pushed(peer_id: int) -> void:
	if peer_id == multiplayer.get_unique_id():
		process_mode = PROCESS_MODE_DISABLED

func _on_client_occupier_relinquished(peer_id: int) -> void:
	if peer_id == multiplayer.get_unique_id():
		process_mode = PROCESS_MODE_DISABLED

func _on_inventory_component_edited() -> void:
	var item = inventory.peek_item(0)

	if item and item.world_model:
		if _item_model:
			_item_model.queue_free()
			_item_model = null
		_item_model_scene = item.world_model

func _consume_cast_result(result: Dictionary):
	if result:
		var item = inventory.peek_item(0)

		if not item:
			return

		match item.id:
			# ItemRegistry.IDs.GroundRod:
			# 	if not _item_model:
			# 		_item_model = _item_model_scene.instantiate()
			# 		add_child(_item_model)

			# 	_item_model.global_position = result.get("position") + Vector3(0, 0.5, 0)
			# 	_item_model.global_rotation = Vector3.ZERO
				
			# 	model_controller.toggle_item_visibility(false)
			_:
				if _item_model:
					remove_child(_item_model)
					_item_model = null
				model_controller.toggle_item_visibility(true)
	else:
		if _item_model:
			remove_child(_item_model)
			_item_model = null
		model_controller.toggle_item_visibility(true)
