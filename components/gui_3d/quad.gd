extends MeshInstance3D

@export var viewport: SubViewport 

func _ready() -> void:
	get_surface_override_material(0).albedo_texture = viewport.get_texture()
