extends TileMapLayer
class_name UpdateTileMapLayer

const HEX_SIZE: int = 64 #px
var _update_fn: Dictionary = {} # of Dictionary of Callable

func update_tile(coords: Vector2i, fn: Callable):
	_update_fn[coords] = fn
	notify_runtime_tile_data_update()

func _use_tile_data_runtime_update(coords: Vector2i):
	if not _update_fn.has(coords): return false
	return true

func _tile_data_runtime_update(coords: Vector2i, tile_data: TileData):
	if not _update_fn.has(coords): return false
	var fn: Callable = _update_fn[coords]
	fn.call(tile_data)

func load_level(data: BattleArea.LevelData):
	clear()
	for i in range(tile_set.get_source_count()):
		var id = tile_set.get_source_id(i)
		tile_set.remove_source(id)
	var existing_tiles = []
	for i in range(len(data.tiles)):
		#var sprite = ImageTexture.create_from_image(Image.load_from_file("res://Images/Hexes/" + data.tiles[i]))
		var sprite := load("res://Images/Hexes/" + data.tiles[i])
		var atlas := AtlasTexture.new()
		atlas.atlas = sprite
		var source := TileSetAtlasSource.new()
		source.texture = atlas
		source.texture_region_size = Vector2i(HEX_SIZE, HEX_SIZE)
		tile_set.add_source(source, i)
	for tile in data.map:
		if [tile.tile_set_id, tile.tile_set_position] not in existing_tiles:
			tile_set.get_source(tile.tile_set_id).create_tile(tile.tile_set_position)
			existing_tiles.append([tile.tile_set_id, tile.tile_set_position])
		set_cell(tile.pos, tile.tile_set_id, tile.tile_set_position)
