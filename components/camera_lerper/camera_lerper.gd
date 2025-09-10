class_name CameraLerper extends Node3D

@export var camera: Camera3D
@export var camera_anchor: Node3D
@export var camera_lerp_speed: float = 1

func lerp_camera(start_position_global: Vector3, start_rotation_global: Vector3):
	camera.global_position = start_position_global
	#camera.quaternion = Quaternion.from_euler(start_rotation_global)
	camera.global_rotation = start_rotation_global

	camera.make_current()

	var tween = get_tree().create_tween()
	tween.set_parallel(true)
	tween.tween_property(camera, "global_position", camera_anchor.global_position, camera_lerp_speed)
	tween.tween_property(camera, "quaternion", camera_anchor.quaternion, camera_lerp_speed)
	tween.set_trans(Tween.TransitionType.TRANS_LINEAR)