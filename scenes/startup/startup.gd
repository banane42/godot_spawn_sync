extends Node

const PORT = 42069

#TODO Move to level manager
@export var level_spawner: MultiplayerSpawner

func _enter_tree() -> void:
	level_spawner.spawn_function = spawn_level

func _on_host_pressed():
	MultiplayerManager.configure_for_host()
	new_start_game()

func _on_connect_pressed():
	MultiplayerManager.configure_for_client()
	new_start_game()

func new_start_game():
	$UI.hide()
	
	if multiplayer.is_server():
		level_spawner.spawn(0)

#TODO Move to level manager
func spawn_level(index: int) -> Node:
	var level_res: Resource = load(level_spawner.get_spawnable_scene(index))
	var level = level_res.instantiate()
	return level

#TODO Move to level manager
func change_level(scene: PackedScene):
	var level = $Level
	for c in level.get_children():
		level.remove_child(c)
		c.queue_free()
	
	level.add_child(scene.instantiate())
