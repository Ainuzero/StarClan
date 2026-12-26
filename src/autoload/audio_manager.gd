extends Node
# AudioManager (dasar): membuat bus Musik, SFX, UI, Ambient di bawah Master saat _ready bila belum ada.
# API: set_bus_volume(bus, linear); play_sfx(id); play_music(id, fade=1.0).
# Membaca data/audio_catalog.json {"rows":[{"id","path","bus","loop","pack"}]} lewat DataDB tabel &"audio".
# id/berkas tak ada -> diam (push_warning sekali). Pool 8 AudioStreamPlayer untuk SFX.

const POOL_SIZE: int = 8

var _buses: Dictionary = {}
var _sfx_players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _index: int = 0
var _warned: Dictionary = {}


func _ready() -> void:
	_ensure_buses()
	for key: StringName in [&"music", &"sfx", &"ui", &"ambient"]:
		var bus: int = AudioServer.get_bus_index(str(key))
		if bus == -1:
			bus = AudioServer.bus_count
			AudioServer.add_bus()
			AudioServer.set_bus_name(bus, str(key))
		_buses[key] = bus

	_sfx_players.clear()
	for i: int in range(POOL_SIZE):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = "sfx"
		add_child(p)
		_sfx_players.append(p)

	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "music"
	add_child(_music_player)


func _ensure_buses() -> void:
	for key: StringName in [&"music", &"sfx", &"ui", &"ambient"]:
		if AudioServer.get_bus_index(str(key)) == -1:
			var bus := AudioServer.bus_count
			AudioServer.add_bus()
			AudioServer.set_bus_name(bus, str(key))


func set_bus_volume(bus: StringName, linear: float) -> void:
	var idx: int = AudioServer.get_bus_index(str(bus))
	if idx == -1:
		push_warning("AudioManager: bus tak ada: " + str(bus))
		return
<<<<<<< HEAD
	AudioServer.set_bus_volume_db(idx, AudioServer.linear_to_db(linear))
=======
	AudioServer.set_bus_volume_db(idx, linear_to_db(linear))
>>>>>>> origin2/main


func play_sfx(id: StringName) -> void:
	var stream := _lookup_stream(id)
	if stream == null:
		return
	var p: AudioStreamPlayer = _sfx_players[_index]
	_index = (_index + 1) % POOL_SIZE
	p.stream = stream
	p.play()


func play_music(id: StringName, fade: float = 1.0) -> void:
	var stream := _lookup_stream(id)
	if stream == null:
		return
	_music_player.stream = stream
	_music_player.volume_db = -80.0
	_music_player.play()
	if fade > 0.0:
		var tw := create_tween()
		tw.tween_property(_music_player, "volume_db", 0.0, fade)


func _lookup_stream(id: StringName) -> AudioStream:
	if not DataDB.has_table(&"audio"):
		return null
	var row: Dictionary = DataDB.row(&"audio", id)
	if row.is_empty():
		_warn_once(id)
		return null
	var path: String = str(row.get("path", ""))
	if path.is_empty():
		_warn_once(id)
		return null
	var stream := load(path) as AudioStream
	if stream == null:
		_warn_once(id)
		return null
	return stream


func _warn_once(id: StringName) -> void:
	if _warned.has(id):
		return
	_warned[id] = true
	push_warning("AudioManager: audio tak ditemukan: " + str(id))
