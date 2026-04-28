class_name EconomyManager
extends Node

signal coins_changed(new_amount: int)

@export var starting_coins: int = 100
var current_coins: int = 0


func _ready() -> void:
	current_coins = starting_coins
	call_deferred("emit_signal", "coins_changed", current_coins)

func add_coins(amount: int) -> void:
	current_coins += amount
	coins_changed.emit(current_coins)

func can_afford(amount: int) -> bool:
	return current_coins >= amount
	

func spend_coins(amount: int) -> void:
	if can_afford(amount):
		current_coins -= amount
		coins_changed.emit(current_coins)
