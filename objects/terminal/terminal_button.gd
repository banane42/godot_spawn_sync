class_name TerminalButton extends Node3D

signal pressed()

@export var button_top: Node3D

var _interactable = true

func _on_area_3d_input_event(_camera:Node, event: InputEvent, _event_position:Vector3, _normal:Vector3, _shape_idx:int) -> void:
	if event is InputEventMouseButton:
		event = event as InputEventMouseButton
		if _interactable and event.button_index == MOUSE_BUTTON_LEFT:
			_press.rpc()

@rpc("any_peer", "call_local", "reliable")
func _press():
	_interactable = false
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT_IN)
	tween.set_trans(Tween.TransitionType.TRANS_CUBIC)
	tween.tween_property(button_top, "position:y", 0.109, 1)
	tween.tween_property(button_top, "position:y", 0.194, 1)
	tween.tween_callback(func ():
		_interactable = true
	)
	pressed.emit()
