extends Node
## Autoload "Audio": musik (crossfade), suara lingkungan, dan efek suara.

const DIR := "res://assets/audio/"
const SFX_NAMES := ["step_1", "step_2", "jump", "land", "coin", "crystal", "checkpoint", "portal",
	"click", "pause", "unpause", "win", "gameover", "hurt", "stomp", "crumble", "portal_hum"]
const MUSIC_DB := -8.0
const AMBIENCE_DB := -10.0
const SILENT_DB := -50.0

var current_music := ""
var current_ambience := ""
var _music: Array[AudioStreamPlayer] = []
var _ambience: AudioStreamPlayer
var _active := 0
var _sfx: Array[AudioStreamPlayer] = []
var _next_sfx := 0
var _sounds := {}
var _fades := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	for i in 2:
		_music.append(_new_player("Music"))
	_ambience = _new_player("SFX")
	for i in 10:
		_sfx.append(_new_player("SFX"))
	for sound in SFX_NAMES:
		_sounds[sound] = load(DIR + sound + ".ogg")
	_sounds["portal_hum"].loop = true

func _new_player(bus: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player

func stream(sound: String) -> AudioStream:
	return _sounds.get(sound)

func set_volumes(music: float, sfx: float) -> void:
	for pair in [["Music", music], ["SFX", sfx]]:
		var index := AudioServer.get_bus_index(pair[0])
		var value: float = pair[1]
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value, 0.0001)))
		AudioServer.set_bus_mute(index, value <= 0.0)

func _fade(player: AudioStreamPlayer, db: float, time: float, stop_after := false) -> void:
	if _fades.has(player) and _fades[player].is_valid():
		_fades[player].kill()
	var tween := create_tween()
	tween.tween_property(player, "volume_db", db, time)
	if stop_after:
		tween.tween_callback(player.stop)
	_fades[player] = tween

## Lagu yang sama tidak dimulai ulang (mis. saat "Ulangi Level").
func play_music(track: String) -> void:
	var old := _music[_active]
	if track == current_music and old.playing:
		_fade(old, MUSIC_DB, 0.4)
		return
	current_music = track
	_active = 1 - _active
	var new_player := _music[_active]
	var music: AudioStreamOggVorbis = load(DIR + "music_" + track + ".ogg")
	music.loop = true
	_fade(old, SILENT_DB, 0.8, true)
	new_player.stream = music
	new_player.volume_db = SILENT_DB
	new_player.play()
	_fade(new_player, MUSIC_DB, 0.8)

func play_ambience(theme: String) -> void:
	if theme == current_ambience and _ambience.playing:
		_fade(_ambience, AMBIENCE_DB, 0.4)
		return
	current_ambience = theme
	if theme == "":
		_fade(_ambience, SILENT_DB, 0.5, true)
		return
	var sound: AudioStreamOggVorbis = load(DIR + "amb_" + theme + ".ogg")
	sound.loop = true
	_ambience.stream = sound
	_ambience.volume_db = SILENT_DB
	_ambience.play()
	_fade(_ambience, AMBIENCE_DB, 1.0)

## Saat jeda, musik dikecilkan tetapi tidak diputus.
func set_ducked(ducked: bool) -> void:
	# Jangan hidupkan kembali musik yang sedang dihentikan oleh jingle.
	if current_music != "" and _music[_active].playing:
		_fade(_music[_active], MUSIC_DB - (10.0 if ducked else 0.0), 0.25)

func play(sound: String) -> void:
	if not _sounds.has(sound):
		return
	if sound == "win" or sound == "gameover":
		# Hentikan musik agar jingle tidak bertumpuk.
		_fade(_music[_active], SILENT_DB, 0.3, true)
		current_music = ""
	var player := _sfx[_next_sfx]
	_next_sfx = (_next_sfx + 1) % _sfx.size()
	player.stream = _sounds[sound]
	player.pitch_scale = randf_range(0.92, 1.08) if sound.begins_with("step") else 1.0
	player.play()
