extends Node

var player_manager: PlayerManager
var object_manager: ObjectManager

func configure_player_manager(pm: PlayerManager):
	assert(player_manager == null, "Attempting to set player_manager singleton after it was already set")
	player_manager = pm

func deconfigure_player_manager():
	player_manager = null

func configure_object_manager(om: ObjectManager):	
	assert(object_manager == null, "Attempting to set object_manager singleton after it was already set")
	object_manager = om

func deconfigure_object_manager():
	object_manager = null