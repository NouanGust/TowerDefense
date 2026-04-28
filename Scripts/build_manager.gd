class_name BuildManager
extends Node2D

@export_category("System References")
@export var level_manager: LevelManager
@export var economy_manager: EconomyManager

@export_category("Build Settings")
@export var tower_scene: PackedScene
@export var tower_cost: int = 50

@onready var ghost_sprite: Sprite2D = $GhostSprite

var is_building: bool = false

func _ready() -> void:
	ghost_sprite.visible = false

func start_building() -> void:
	is_building = true
	ghost_sprite.visible = true


func cancel_building() -> void:
	is_building = false
	ghost_sprite.visible = false


func _unhandled_input(event) -> void:
	if event.is_action_pressed("Build"):
		print("Construindo...")
		start_building()
		return
	
	if not is_building: return
	
	var mouse_pos = get_global_mouse_position()
	
	
	if event is InputEventMouseMotion:
		if level_manager:
			ghost_sprite.global_position = level_manager.get_snapped_position(mouse_pos)
			
			if level_manager.is_spot_buildable(mouse_pos) and economy_manager.can_afford(tower_cost):
				ghost_sprite.modulate = Color(0.2, 1.0, 0.2, 0.6)
			else:
				ghost_sprite.modulate = Color(1.0, 0.2, 0.2, 0.6)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_attempt_build(mouse_pos)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel_building()



func _attempt_build(mouse_pos: Vector2) -> void:
	if not level_manager or not economy_manager or not tower_scene: return
	
	if not level_manager.is_spot_buildable(mouse_pos):
		print("[BuildManager] Local inválido!")
		return
	
	if not economy_manager.can_afford(tower_cost):
		print("[BuildManager] Saldo insuficiente!")
		return
		
	economy_manager.spend_coins(tower_cost)
	var tower_instance = tower_scene.instantiate()
	tower_instance.global_position = level_manager.get_snapped_position(mouse_pos)
	level_manager.add_child(tower_instance)
	level_manager.ocuppy_spot(mouse_pos)
	print("[BuildManager] Torre construída! Saldo restante %d" %[economy_manager.current_coins])
	cancel_building()
