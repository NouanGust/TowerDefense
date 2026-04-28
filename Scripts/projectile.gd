class_name Projectile
extends Area2D

var speed: float = 400.0
var damage: int = 10
var target: Node2D


func _process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
	
	var direction = global_position.direction_to(target.global_position)
	global_position += direction * speed * delta
	
	look_at(target.global_position)


func _on_area_entered(area: Area2D):
	if area == target:
		if area.has_method("take_damage"):
			area.take_damage(damage)
			queue_free()
