class_name PlaceholderObject extends Node3D

@export var mesh: MeshInstance3D
@export var text_mesh: TextMesh
	
func set_text(s: String):
	text_mesh.width = 128
	text_mesh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_mesh.text = s
	var a = ArrayMesh.new()
	a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, text_mesh.get_mesh_arrays())
	mesh.mesh = a
