@tool
class_name BattleArea
extends Node2D

class CharacterData:
	var scene: String
	var pos: Vector2i

	static func from_dict(data: Dictionary) -> CharacterData:
		var instance = CharacterData.new()
		if not (data.has("scene") and data.has("pos")):
			return null
		instance.scene = data["scene"]
		instance.pos = Vector2i(data["pos"][0], data["pos"][1])
		return instance

class LevelTileData:
	var tile_set_id: int
	var tile_set_position: Vector2i
	var pos: Vector2i

	static func from_dict(data: Dictionary) -> LevelTileData:
		var instance = LevelTileData.new()
		if not (data.has("tiles") and data.has("tile_pos") and data.has("pos")):
			return null
		instance.tile_set_id = data["tiles"]
		instance.tile_set_position = Vector2i(data["tile_pos"][0], data["tile_pos"][1])
		instance.pos = Vector2i(data["pos"][0], data["pos"][1])
		return instance

class LevelData:
	var level_name: String
	var tiles: Array[String]
	var map: Array[LevelTileData]
	var characters: Array[CharacterData]

	static func from_dict(data: Dictionary) -> LevelData:
		var instance = LevelData.new()
		if not (data.has("name") and data.has("tiles") and data.has("map") and data.has("characters")):
			return null
		instance.level_name = data["name"]
		var tilesets: Array[String] = []
		for tileset in data["tiles"]:
			tilesets.append(tileset)
		instance.tiles = tilesets
		var parsed_map: Array[LevelTileData] = []
		for tile in data["map"]:
			var parsed = LevelTileData.from_dict(tile)
			if parsed == null:
				return null
			parsed_map.append(parsed)
		instance.map = parsed_map
		var parsed_characters: Array[CharacterData] = []
		for character in data["characters"]:
			var parsed = CharacterData.from_dict(character)
			if parsed == null:
				return null
			parsed_characters.append(parsed)
		instance.characters = parsed_characters
		return instance

	static func from_file(file_name: String) -> LevelData:
		var data = JSON.parse_string(FileAccess.get_file_as_string("res://Data/Levels/" + file_name + ".json"))
		return LevelData.from_dict(data)


@onready var tile_map: UpdateTileMapLayer = $TileMapLayer
@onready var camera: Camera = $Camera

@export var level: String = "test":
	set(value):
		level = value
		load_level()

var characters: Array[Character] = []

func _ready() -> void:
	load_level()

func _validate_property(property: Dictionary) -> void:
	if property.name != "level":
		return
	var levels = []
	var dir := DirAccess.open("res://Data/Levels")
	if dir == null: printerr("Could not open folder"); return
	dir.list_dir_begin()
	for file: String in dir.get_files():
		levels.append(file.trim_suffix(".json"))
	property.hint = PROPERTY_HINT_ENUM
	property.hint_string = ",".join(levels)

#Testing Stuff
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
			var tile = get_tile_from_screen(event.global_position)
			
			print("CLICKED on tile: ", tile)

func load_level():
	var level_data = LevelData.from_file(level)
	if level_data == null:
		push_error("Level '" + level +"' could not be loaded.")
		get_tree().quit(1)
	tile_map.load_level(level_data)
	load_characters(level_data.characters)
	print(level_data.level_name)

func load_characters(character_data: Array[CharacterData]) -> void:
	for character in characters:
		remove_child(character)
		character.queue_free()
	for character in character_data:
		var node: Character = load("res://Scenes/" + character.scene + ".tscn").instantiate()
		characters.append(node)
		add_child(node)
		teleport_character(node, character.pos)

func get_tile_from_screen(pos: Vector2) -> Vector2i:
	return get_tile_from_global(camera.screen_to_global(pos))

func get_tile_from_global(pos: Vector2) -> Vector2i:
	return tile_map.local_to_map(tile_map.to_local(pos))

func get_global_from_tile(tile: Vector2i):
	var tile_data = tile_map.get_cell_tile_data(tile)
	if tile_data == null:
		return null
	return tile_map.to_global(tile_map.map_to_local(tile) + Vector2(tile_data.texture_origin))

# Return true if tile valid
func teleport_character(character: Character, tile: Vector2i) -> bool:
	var target_pos = get_global_from_tile(tile)
	if target_pos == null:
		return false
	character.global_position = target_pos
	return true

# Return true if move was successfull
func move_character(character: Character, movement: Vector2i) -> bool:
	var start_tile = get_tile_from_global(character.global_position)
	var target_tile = start_tile + movement
	return teleport_character(character, target_tile)
