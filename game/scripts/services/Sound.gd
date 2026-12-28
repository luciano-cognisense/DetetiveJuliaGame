extends Node
# Toca todos os sons do jogo. Os arquivos vêm de tools/clay/sounds.py, já com os volumes equilibrados.


signal played(name, volume, pitch)

const VOICES = 10
const FADE_IN = 1.2
const FADE_OUT = 0.6
# Quantas versões existem de cada som que se repete muito
const TAKES = {"bump_1": 3, "bump_2": 3, "bump_3": 3, "bump_4": 3}
# Variação de altura, para o mesmo som nunca sair igual duas vezes
const VARIATION = {"bump": 0.05, "push": 0.05, "step": 0.09, "swipe": 0.05, "tap": 0.03, "back": 0.03, "wind": 0.07, "hole": 0.03}
const EFFECTS = [
	"tap", "back", "blocked", "swipe", "wear_on", "wear_off", "new_item", "treasure", "lose", "title", "assemble", "hole_in", "hole_out", "wind",
	"step_room", "slide_away", "step_grass", "step_crystal", "medal_bronze", "medal_silver", "medal_gold",
	"quack", "bark", "growl", "splash", "bike_bell", "boing", "crunch", "honk", "drumroll", "applause", "robot_beep", "robot_happy", "robot_scared", "robot_sad", "vacuum", "snore", "scrape", "twinkle", "push_1", "push_2", "push_3", "push_4", "bump_1_1", "bump_1_2", "bump_1_3", "bump_2_1", "bump_2_2", "bump_2_3",
	"bump_3_1", "bump_3_2", "bump_3_3", "bump_4_1", "bump_4_2", "bump_4_3"]

# Usado pelos testes automáticos
var muted = false

var _streams = {}
var _voices = []
var _next_voice = 0
var _tracks = {}
var _last_take = {}
var _answer = "tap"


func _ready():
	randomize()
	for name in EFFECTS:
		_streams[name] = load("res://audio/fx/" + name + ".wav")
	for _i in range(VOICES):
		var voice = AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)
	get_tree().connect("node_added", self, "_on_node_added")


func is_enabled():
	return not muted and DataService._get_fx_enabled_status()


# volume: 1 = como no arquivo
func play(name, volume = 1.0):
	if not is_enabled():
		return
	var file = name
	if TAKES.has(name):
		# Nunca a mesma versão duas vezes seguidas
		var take = (_last_take.get(name, 0) + 1 + randi() % (TAKES[name] - 1)) % TAKES[name]
		_last_take[name] = take
		file += "_" + String(take + 1)
	var range_ = VARIATION.get(name.split("_")[0], 0.0)
	var voice = _free_voice()
	voice.stream = _streams[file]
	voice.volume_db = linear2db(volume)
	voice.pitch_scale = 1.0 + rand_range(-range_, range_)
	voice.play()
	emit_signal("played", file, volume, voice.pitch_scale)


func _free_voice():
	for voice in _voices:
		if not voice.playing:
			return voice
	_next_voice = (_next_voice + 1) % VOICES
	return _voices[_next_voice]


# Efeito contínuo, como o da Júlia escorregando. Quem pede cuida do volume e de tocar e parar
func looped(name):
	var stream = load("res://audio/fx/" + name + ".wav")
	stream.loop_mode = AudioStreamSample.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(round(stream.get_length() * stream.mix_rate))
	var player = AudioStreamPlayer.new()
	player.stream = stream
	return player


# Define as faixas longas da tela atual. As que já estavam tocando seguem de onde estão, sem recomeçar
func set_tracks(names, volume = 1.0):
	for name in _tracks:
		_tracks[name]["target"] = volume if name in names else 0.0
	for name in names:
		if not _tracks.has(name):
			var player = AudioStreamPlayer.new()
			player.stream = load("res://audio/music/" + name + ".ogg")
			player.stream.loop = true
			add_child(player)
			_tracks[name] = {"player": player, "level": 0.0, "target": volume}


func fade_track(name):
	if _tracks.has(name):
		_tracks[name]["target"] = 0.0


func _process(delta):
	var enabled = is_enabled()
	for name in _tracks.keys():
		var track = _tracks[name]
		var player = track["player"]
		if not enabled:
			track["level"] = 0.0
			player.stop()
			if track["target"] > 0.0:
				continue
		track["level"] = move_toward(track["level"], track["target"], delta / (FADE_IN if track["target"] > track["level"] else FADE_OUT))
		if track["level"] <= 0.0 and track["target"] <= 0.0:
			player.queue_free()
			_tracks.erase(name)
			continue
		player.volume_db = linear2db(max(track["level"], 0.0001))
		if not player.playing:
			player.play()


# Todo botão do jogo faz som ao ser tocado
func _on_node_added(node):
	if node is TouchScreenButton and not node.is_connected("pressed", self, "_on_button_pressed"):
		node.connect("pressed", self, "_on_button_pressed", [node.name], CONNECT_DEFERRED)


# O som do botão sai no fim do quadro, então a tela pode trocá-lo ao atender o toque ("" = nenhum)
func answer(name):
	_answer = name


func _on_button_pressed(name):
	if _answer == "tap" and name in ["Back", "Menu", "No", "Close"]:
		_answer = "back"
	if _answer != "":
		play(_answer)
	_answer = "tap"
