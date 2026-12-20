extends Node
var theme = AudioStreamPlayer.new()
var bed = AudioStreamPlayer.new()
var source = AudioStreamPlayer3D.new()
var fx = AudioStreamPlayer.new()
var step = 0.
var tracks = {
	"nocturne":preload("res://art/sound/nocturne.wav"),
	"rain":preload("res://art/sound/rain.wav"),
	"harbor":preload("res://art/sound/harbor.wav"),
	"mill":preload("res://art/sound/mill.wav"),
	"door":preload("res://art/sound/door.wav"),
	"step":preload("res://art/sound/step.wav"),
	"shutter":preload("res://art/sound/shutter.wav")}
var gain={}
func _ready():
	for player in [theme,bed,source,fx]: add_child(player)
	for name in ["nocturne","rain","mill","harbor"]:
		var stream=tracks[name]
		stream.loop_end=int(stream.get_length()*stream.mix_rate)
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	theme.stream=tracks.nocturne
	bed.stream=tracks.rain
	theme.play()
	bed.play()
	source.position=Vector3(-5,2,-9)
func mix(config):
	for key in ["master","music","weather","effects"]: gain[key]=config.get_value("game",key,.67)
	AudioServer.set_bus_volume_db(0,linear_to_db(gain.master))
	theme.volume_db=linear_to_db(.55*gain.music)
	fx.volume_db=linear_to_db(.43*gain.effects)
	source.volume_db=linear_to_db(.48*gain.weather)
func sound(key):
	fx.stream=tracks[key]
	fx.play()
func step_world(world,dt):
	var outside=world.menu or world.sim.s.room<0
	var rain=world.menu or world.sim.weather() in [1,3]
	bed.volume_db=linear_to_db(gain.weather*(.29 if outside else .055)* (1. if rain else .21))
	if outside and not world.menu and world.sim.s.district in [1,4]:
		var desired=tracks.harbor if world.sim.s.district==1 else tracks.mill
		if source.stream!=desired or not source.playing:
			source.stream=desired
			source.play()
	elif source.playing: source.stop()
	if not world.paused and world.hero_speed>.2:
		step+=dt
		if step>.98/sqrt(world.hero_speed)*.72:
			step=0
			if not fx.playing: sound("step")
func silence():
	for player in [theme,bed,source,fx]:
		player.stop()
		player.stream=null
