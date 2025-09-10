class_name InteractionComponent extends Node

signal focused(peer_id: int)
signal unfocused(peer_id: int)
signal interacted(peer_id: int, interaction_type: Type, cast_result: Dictionary)

enum Type {
	Interact,
	PrimaryAction
}

const SIGNAL_FOCUSED = "focused"
const SIGNAL_UNFOCUSED = "unfocused"
const SIGNAL_INTERACTED = "interacted"

var parent: Node

func _ready():
	parent = get_parent()
	connect_parent()

func in_range(player_id: int):
	focused.emit(player_id)

func not_in_range(player_id: int):
	unfocused.emit(player_id)

func on_interact(player_id: int, type: Type, cast_result: Dictionary):
	interacted.emit(player_id, type, cast_result)

func connect_parent():
	parent.add_user_signal(SIGNAL_FOCUSED)
	parent.add_user_signal(SIGNAL_UNFOCUSED)
	parent.add_user_signal(SIGNAL_INTERACTED)
	parent.connect(SIGNAL_FOCUSED, Callable(self, "in_range"))
	parent.connect(SIGNAL_UNFOCUSED, Callable(self, "not_in_range"))
	parent.connect(SIGNAL_INTERACTED, Callable(self, "on_interact"))
