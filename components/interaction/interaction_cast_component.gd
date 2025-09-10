class_name InteractionCastComponent extends Node

@export var camera: Camera3D
@export var interaction_range: float = 2.0
@export var collide_with_bodies := true
@export var collide_with_areas := true
@export_flags_3d_physics var collision_mask: int = 9223372036854775807 #max value

var _previous_cast_collider: Node
var _previous_cast_interaction_result: Dictionary

## Casts a query based on component parameters
## returns the Dictionary result of PhysicsDirectSpaceState3D.intersect_ray
func cast_query() -> Dictionary:
	var camera_center = camera.get_viewport().size * 0.5
	var origin = camera.project_ray_origin(camera_center)
	var end = origin + camera.project_ray_normal(camera_center) * interaction_range

	var query = PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_bodies = collide_with_bodies
	query.collide_with_areas = collide_with_areas
	query.collision_mask = collision_mask

	var cast_result: Dictionary = camera.get_world_3d().direct_space_state.intersect_ray(query)

	return cast_result

## Performs the same actions as cast_query except if the result has an
## InteractionComponent signal, will cause those nodes to emit the apprpriate siganl
## returns the Dictionary result of PhysicsDirectSpaceState3D.intersect_ray
func cast_interaction_query(peer_id: int) -> Dictionary:
	# Need to check if valid since objects can be freed
	if not is_instance_valid(_previous_cast_collider):
		_previous_cast_collider = null

	var cast_result: Dictionary = cast_query()
	var cast_collider = cast_result.get("collider")

	if cast_collider != _previous_cast_collider:
		if _previous_cast_collider and _previous_cast_collider.has_user_signal(InteractionComponent.SIGNAL_UNFOCUSED):
			_previous_cast_collider.emit_signal(InteractionComponent.SIGNAL_UNFOCUSED, peer_id)
		
	_previous_cast_collider = cast_collider

	if _previous_cast_collider and _previous_cast_collider.has_user_signal(InteractionComponent.SIGNAL_FOCUSED):
		_previous_cast_collider.emit_signal(InteractionComponent.SIGNAL_FOCUSED, peer_id)

	_previous_cast_interaction_result = cast_result

	return cast_result

func cast_interaction_action(peer_id: int, type: InteractionComponent.Type):
	if _previous_cast_collider and _previous_cast_collider.has_user_signal(InteractionComponent.SIGNAL_INTERACTED):
		_previous_cast_collider.emit_signal(InteractionComponent.SIGNAL_INTERACTED, peer_id, type, _previous_cast_interaction_result)
