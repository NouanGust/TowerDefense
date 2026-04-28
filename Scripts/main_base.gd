class_name MainBase
extends Area2D

@export var health_component: Health_component

func _ready() -> void:
	if health_component:
		health_component.died.connect(_on_base_destroyed)
		health_component.health_changed.connect(_on_health_changed)
	else:
		push_warning("[Main Base] Sem componente de vida!")

func recive_damage(amount: int) -> void:
	if health_component:
		health_component.taka_damage(amount)
		

func _on_base_destroyed() -> void:
	print("[MainBase] Base destruida! Game Over")
	queue_free()
	
func _on_health_changed(current: int, maximum: int) -> void:
	print("[MainBase] Vida atualizada: %d / %d" %[current, maximum])
