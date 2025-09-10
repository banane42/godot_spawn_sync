class_name PlayerController extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const LOOK_SENSITIVITY = 0.005

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var peer_id: int = -1

@export var model_controller: PlayerModelController
@export var ui: Control
@export_category("Camera")
@export var camera_mount: Node3D
@export var camera: Camera3D
@export var fov: Vector2
@export var zoom_speed: float = 1

@export_category("Components")
@export var interaction_cast_comp: InteractionCastComponent
@export var occupier: ClientOccupier
@export var inventory: InventoryComponent

var client_controller: ClientController = null

func _ready() -> void:
	set_physics_process(multiplayer.is_server())
	set_process(false)

	ui.hide()

	if multiplayer.is_server():
		occupier.request_control(peer_id)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta

	if client_controller:
		_collect_player_input()

	move_and_slide()

	if client_controller:
		_check_interations()

func _process(delta: float) -> void:
	if client_controller.is_secondary_action:
		camera.fov = lerp(camera.fov, fov.x, zoom_speed * delta)
	else:
		camera.fov = lerp(camera.fov, fov.y, zoom_speed * delta)
	camera.fov = clampf(camera.fov, fov.x, fov.y)


func _collect_player_input():
	# Handle jump.
	if client_controller.is_jumping and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction = (transform.basis * Vector3(
		client_controller.input_direction.x, 
		0, 
		client_controller.input_direction.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	rotate_y(-client_controller.mouse_motion.x * LOOK_SENSITIVITY)
	camera_mount.rotate_x(client_controller.mouse_motion.y * LOOK_SENSITIVITY)
	camera_mount.rotation.x = clamp(camera_mount.rotation.x, -PI * 0.5, PI * 0.5)

func _check_interations():
	var _cast_result = interaction_cast_comp.cast_interaction_query(peer_id)

	if client_controller.is_interacting:
		interaction_cast_comp.cast_interaction_action(peer_id, InteractionComponent.Type.Interact)

	if client_controller.is_primary_action:
		interaction_cast_comp.cast_interaction_action(peer_id, InteractionComponent.Type.PrimaryAction)
		model_controller.primary_action_firing()

func _on_client_occupier_active(_peer_id: int, cc: ClientController):
	Utils.mprint(str("Player Occupied active: %s" % [cc]))
	client_controller = cc

	# Only run this if on local client
	if peer_id == multiplayer.get_unique_id():
		client_controller = MultiplayerManager.client_manager.local_client_controller
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		camera.make_current()
		set_process(true)
		ui.show()

func _on_client_occupier_pushed(_peer_id: int) -> void:
	Utils.mprint(str("Player Occupied pushed"))
	_on_not_occupied.call_deferred()
	# Only run this if on local client
	if peer_id == multiplayer.get_unique_id():
		set_process(false)

func _on_client_occupier_relinquished(_peer_id: int) -> void:
	Utils.mprint(str("Player Occupied relinquished"))
	_on_not_occupied.call_deferred()
	# Only run this if on local client
	if peer_id == multiplayer.get_unique_id():
		set_process(false)

func _on_not_occupied():
	if multiplayer.is_server():
		velocity = Vector3.ZERO

	client_controller = null
	ui.hide()

func _on_inventory_component_edited() -> void:
	pass
	# var p = ""
	# for item in inventory.items:
	# 	p += str(item.id) + "\nExtras:" + str(item.extras) + "\n"
	# Utils.mprint(p)
	# Utils.mprint(str("Inventory Updated for player ", peer_id))
