extends Node
## Audio manager managing Master, Music, SFX, UI, and Ambient buses (Autoload without class_name).

const BUS_MASTER: StringName = &"Master"
const BUS_MUSIC: StringName = &"Music"
const BUS_SFX: StringName = &"SFX"
const BUS_UI: StringName = &"UI"
const BUS_AMBIENT: StringName = &"Ambient"

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_pool_index: int = 0


func _ready() -> void:
	_ensure_buses()
	_init_sfx_pool()


func set_bus_volume(bus: StringName, linear: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus)
	if idx == -1:
		return
	var db: float = linear_to_db(clampf(linear, 0.0, 1.0))
	AudioServer.set_bus_volume_db(idx, db)


func play_sfx(id: StringName) -> void:
	if _sfx_players.is_empty():
		return
	var player: AudioStreamPlayer = _sfx_players[_sfx_pool_index]
	_sfx_pool_index = (_sfx_pool_index + 1) % _sfx_players.size()
	var path: String = "res://assets/audio/sfx/%s.wav" % String(id)
	if ResourceLoader.exists(path):
		var stream: AudioStream = load(path) as AudioStream
		if stream != null:
			player.stream = stream
			player.play()


func play_music(_id: StringName, _fade: float = 1.0) -> void:
	pass


func _ensure_buses() -> void:
	var bus_names: Array[StringName] = [BUS_MUSIC, BUS_SFX, BUS_UI, BUS_AMBIENT]
	for bname: StringName in bus_names:
		var name_str: String = String(bname)
		if AudioServer.get_bus_index(name_str) == -1:
			var idx: int = AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, name_str)
			AudioServer.set_bus_send(idx, BUS_MASTER)


func _init_sfx_pool() -> void:
	for i: int in range(8):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = String(BUS_SFX)
		add_child(p)
		_sfx_players.append(p)
