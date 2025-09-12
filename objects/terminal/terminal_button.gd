class_name TerminalButton extends Node3D

signal pressed()

var _interactable = true

func _on_area_3d_input_event(camera:Node, event:InputEvent, event_position:Vector3, normal:Vector3, shape_idx:int) -> void:
	if event is InputEventMouseButton:
		event = event as InputEventMouseButton

