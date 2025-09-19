class_name PlayerController extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const LOOK_SENSITIVITY = 0.005

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var peer_id: int = -1

@export var model_controller: PlayerModelController
@export var ui: Control

@export_category("Attibutes")
@export var mass: float = 100
@export  var rigidbody_push_force: float = 5 # rigidbody_push_force is a magic number, adjust to your needs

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

	_push_away_rigid_bodies()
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

# Credit to Majikayo Games
# https://www.youtube.com/watch?v=Uh9PSOORMmA 
# https://github.com/majikayogames/SimpleFPSController 
func _push_away_rigid_bodies():
	for i in get_slide_collision_count():
		var collision: KinematicCollision3D = get_slide_collision(i)
		var collider = collision.get_collider()
		if not collision.get_collider() is RigidBody3D:
			continue

		var push_dir = -collision.get_normal()
		# How much velocity the object needs to increase to match player velocity in the push direction
		var velocity_diff_in_push_dir = velocity.dot(push_dir) - collider.linear_velocity.dot(push_dir)
		# Only count velocity towards push dir, away from character
		velocity_diff_in_push_dir = max(0.0, velocity_diff_in_push_dir)
		# Objects with more mass than us should be harder to push. But doesn't really make sense to push faster than we are going
		var mass_ratio = min(1.0, mass / collider.mass)
		# Don't push object from above/below
		push_dir.y = 0
		# rigidbody_push_force is a magic number, adjust to your needs
		var push_force = mass_ratio * rigidbody_push_force
		collider.apply_impulse(push_dir * velocity_diff_in_push_dir * push_force, collision.get_position() - collider.global_position)

func _on_not_occupied():
	if multiplayer.is_server():
		velocity = Vector3.ZERO

	client_controller = null
	ui.hide()

# ----------
# Occupation
# ----------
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

func _on_inventory_component_edited() -> void:
	pass
	# var p = ""
	# for item in inventory.items:
	# 	p += str(item.id) + "\nExtras:" + str(item.extras) + "\n"
	# Utils.mprint(p)
	# Utils.mprint(str("Inventory Updated for player ", peer_id))
