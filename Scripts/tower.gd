class_name Tower
extends Area2D

@export_category("Combat Stats")
@export var damage: int = 10
@export var fire_rate: float = 2.0
@export var projectile_scene: PackedScene


@onready var weapon_sprite: AnimatedSprite2D = $WeaponSprite
@onready var shoot_point: Marker2D = $WeaponSprite/ShootPoint
@onready var fire_timer: Timer = $FireTimer

var enemies_in_range: Array[Area2D] = []
var current_target: Area2D


func _ready() -> void:
	fire_timer.wait_time = fire_rate


func _physics_process(delta: float) -> void:
	_update_target()
	
	if current_target:
		weapon_sprite.look_at(current_target.global_position)

func _update_target():
	enemies_in_range = enemies_in_range.filter(func(enemy): return is_instance_valid(enemy))
	
	if enemies_in_range.is_empty():
		current_target = null
		fire_timer.stop() 
	else:
		var new_target = enemies_in_range.front()
		
		if current_target != new_target:
			current_target = new_target
			fire_timer.start()    

func _shoot() -> void:
	if not projectile_scene or not current_target: return
	
	var proj_instance = projectile_scene.instantiate() as Projectile
	
	proj_instance.global_position = shoot_point.global_position
	proj_instance.target = current_target
	proj_instance.damage = damage
	
	weapon_sprite.animation = "Attack"
	
	get_tree().current_scene.add_child(proj_instance)
	

func _on_area_entered(area: Area2D) -> void:
	if area is Enemy:
		enemies_in_range.append(area)
		

func _on_area_exited(area: Area2D) -> void:
	if area is Enemy:
		enemies_in_range.erase(area)

func _on_fire_timer_timeout() -> void:
	if is_instance_valid(current_target):
		_shoot()
