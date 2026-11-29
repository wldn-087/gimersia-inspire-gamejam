extends Node

const PREPARATION_BGM: AudioStream = preload("res://assets/Sound/BGM/Preparation Phase.mp3")
const COMBAT_BGM: AudioStream = preload("res://assets/Sound/BGM/Combat Phase.mp3")
const BOSS_BGM: AudioStream = preload("res://assets/Sound/BGM/Boss Battle.mp3")

@export var music_volume_db: float = -8.0
@export var fade_duration: float = 1.5

var _players: Array[AudioStreamPlayer] = []
var _active_player_index: int = 0
var _current_track: AudioStream
var _fade_tween: Tween


func _ready() -> void:
	for i in range(2):
		var player := AudioStreamPlayer.new()
		player.bus = &"Master"
		player.volume_db = -40.0
		add_child(player)
		_players.append(player)


func play_phase_music(phase: StringName, is_boss_day: bool = false) -> void:
	match phase:
		&"PREPARATION", &"RESTING":
			play_bgm(PREPARATION_BGM)
		&"COMBAT":
			play_bgm(BOSS_BGM if is_boss_day else COMBAT_BGM)
		_:
			push_warning("SoundManager: Phase tidak dikenal: %s" % phase)


func play_bgm(track: AudioStream) -> void:
	if track == null:
		return

	var active_player := _players[_active_player_index]
	if _current_track == track and active_player.playing:
		return

	if _fade_tween != null and _fade_tween.is_running():
		_fade_tween.kill()

	var next_index := 1 - _active_player_index
	var next_player := _players[next_index]
	var previous_player := active_player

	next_player.stop()
	next_player.stream = track
	next_player.volume_db = -40.0
	next_player.play()

	_fade_tween = create_tween().set_parallel(true)
	_fade_tween.tween_property(
		next_player,
		"volume_db",
		music_volume_db,
		fade_duration
	)

	if previous_player.playing:
		_fade_tween.tween_property(
			previous_player,
			"volume_db",
			-40.0,
			fade_duration
		)

	_fade_tween.chain().tween_callback(func() -> void:
		previous_player.stop()
		previous_player.volume_db = music_volume_db
	)

	_active_player_index = next_index
	_current_track = track


func stop_bgm() -> void:
	if _players.is_empty():
		return

	if _fade_tween != null and _fade_tween.is_running():
		_fade_tween.kill()

	var active_player := _players[_active_player_index]
	_fade_tween = create_tween()
	_fade_tween.tween_property(
		active_player,
		"volume_db",
		-40.0,
		fade_duration
	)
	_fade_tween.tween_callback(func() -> void:
		active_player.stop()
		_current_track = null
	)
