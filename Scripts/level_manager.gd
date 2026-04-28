class_name LevelManager
extends Node2D

@export_category("Map Setup")
@export var grid_layer: TileMapLayer
@export var enemy_route: Path2D


@export_category("Prefabs")
@export var enemy_scene: PackedScene

var occupied_cells: Array[Vector2i] = []



func _ready() -> void:
	if not grid_layer or not enemy_route:
		push_warning("[Level Manager] Sem mapa e Sem inimigos")
		


func _process(delta: float) -> void:
	pass

func is_spot_buildable(mouse_global_pos: Vector2) -> bool:
	if not grid_layer: return false
	
	var local_pos := grid_layer.to_local(mouse_global_pos)
	var map_pos := grid_layer.local_to_map(local_pos)
	
	var tile_data := grid_layer.get_cell_tile_data(map_pos)
	
	if tile_data and tile_data.get_custom_data("buildable"):
		return not occupied_cells.has(map_pos)
	
	return false

func ocuppy_spot(mouse_global_pos: Vector2) -> void:
	var local_pos = grid_layer.to_local(mouse_global_pos)
	var map_pos = grid_layer.local_to_map(local_pos)
	
	if not occupied_cells.has(map_pos):
		occupied_cells.append(map_pos)


func get_snapped_position(mouse_global_pos: Vector2) -> Vector2:
	var local_pos := grid_layer.to_local(mouse_global_pos)
	var map_pos := grid_layer.local_to_map(local_pos)
	return grid_layer.to_global(grid_layer.map_to_local(map_pos))


func spawn_enemy() -> Enemy:
	if not enemy_route or not enemy_scene: return
	
	var path_follow := PathFollow2D.new()
	path_follow.rotates = false
	path_follow.loop = false
	
	var enemy_instance = enemy_scene.instantiate() as Enemy
	
	path_follow.add_child(enemy_instance)
	enemy_route.add_child(path_follow)
	enemy_instance.reached_base.connect(_on_enemy_recahed_base)
	return enemy_instance


func _on_enemy_recahed_base(damage_amount: int) -> void:
	print("[Level Manager] Inimigo Chegou ao fim da linha!", damage_amount)
