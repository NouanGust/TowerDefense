class_name WaveManager
extends Node

signal wave_started(current_wave: int)
signal wave_completed(current_wave: int)
signal prep_phase_started(time_left: float)
signal game_won()


@export_category("Wave Settings")
@export var level_manager: LevelManager
@export var prep_time_between_waves: float = 5.0
@export var spawn_interval: float = 1.0

@export var enemies_per_wave: Array[int] = [5, 10, 15]

@export var economy_manager: EconomyManager

var current_wave_index: int = 0
var enemies_left_to_spawn: int = 0
var active_enemies_on_map: int = 0

var spawn_timer: Timer
var prep_timer: Timer




# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_timers()
	_start_prep_phase()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	

func _setup_timers() -> void:
	spawn_timer = Timer.new()
	spawn_timer.wait_time = spawn_interval
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)
	
	prep_timer = Timer.new()
	prep_timer.wait_time = prep_time_between_waves
	prep_timer.one_shot = true
	prep_timer.timeout.connect(_start_wave)
	add_child(prep_timer)


func _start_prep_phase() -> void:
	if current_wave_index >= enemies_per_wave.size():
		game_won.emit()
		print("[WaveManager] Todas as ondas foram vencidas!")
		return
	
	print("[WaveManager] Fase de preparação iniciada. Próxima wave em: %s segundos" %[prep_time_between_waves])
	prep_phase_started.emit(prep_time_between_waves)
	prep_timer.start()


func _on_spawn_timer_timeout() -> void:
	if enemies_left_to_spawn > 0:
		_spawn_single_enemy()


func _spawn_single_enemy() -> void:
	if not level_manager: 
		push_error("[WaveManager] FALHA: A variável 'level_manager' está vazia no Inspector!")
		return
	
	var enemy = level_manager.spawn_enemy()
	if enemy:
		enemies_left_to_spawn -= 1
		active_enemies_on_map += 1
		
		enemy.defeated.connect(_on_enemy_removed_from_map.unbind(1))
		enemy.reached_base.connect(_on_enemy_removed_from_map.unbind(1))
		if economy_manager:
			enemy.defeated.connect(economy_manager.add_coins)
	else:
		push_error("[WaveManager] FALHA: O LevelManager não conseguiu criar o inimigo!")
	
	if enemies_left_to_spawn <= 0:
		spawn_timer.stop()


func _start_wave() -> void:
	enemies_left_to_spawn = enemies_per_wave[current_wave_index]
	active_enemies_on_map = 0
	
	print("[WaveManager] Onda %d iniciada! Inimigos: %d" %[current_wave_index + 1, enemies_left_to_spawn])
	wave_started.emit(current_wave_index + 1)
	
	spawn_timer.start()

func _on_enemy_removed_from_map() -> void:
	active_enemies_on_map -= 1
	_check_wave_completion()

func _check_wave_completion() -> void:
	if enemies_left_to_spawn <= 0 and active_enemies_on_map <= 0:
		print("[WaveManager] Onda %d concluída!" %[current_wave_index + 1])
		wave_completed.emit(current_wave_index + 1)
		current_wave_index += 1
		_start_prep_phase()
