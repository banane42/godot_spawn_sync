class_name ItemData extends Resource

@export var id: ItemRegistry.IDs
@export var name: String
@export var description: String
@export var icon: Texture2D

@export_category("World Model")
@export var world_model: PackedScene

@export var extras: Dictionary[String, Variant] = {}
