class_name Enemy
extends Area2D


signal defeated(coin_reward: int)
signal reached_base(damage_amount: int)

@export_category("Enemy Stats")
@export var speed: float = 100.0
@export var damage_to_base: int = 10
@export var reward: int = 5

@export_category("Components")
@export var healt_component: Health_component

@onready var animated_sprites: AnimatedSprite2D = $AnimatedSprite2D


var path_follow: PathFollow2D

var is_dead: bool = false


func _ready() -> void:
	if healt_component:
		healt_component.died.connect(_on_died)
	else:
		push_warning("[Enemy]: Sem componente de vida!")
	
	if get_parent() is PathFollow2D:
		path_follow = get_parent()

func _process(delta: float) -> void:
	if path_follow:
		path_follow.progress += speed * delta
		
	if path_follow.progress_ratio >= 1.0:
		_on_reached_end()
	

func take_damage(amount: int) -> void:
	if healt_component:
		healt_component.taka_damage(amount)
	

func _on_died() -> void:
	if is_dead: return 
	is_dead = true
	animated_sprites.animation = "Death"
	await animated_sprites.animation_finished
	defeated.emit(reward)
	_cleanup()
	

func _on_reached_end() -> void:
	if is_dead: return
	is_dead = true
	reached_base.emit(damage_to_base)
	_cleanup()


func _cleanup() -> void:
	if path_follow:
		path_follow.queue_free()
	else:
		queue_free()
