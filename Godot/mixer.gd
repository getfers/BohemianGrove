extends Node

var clips={}
var loops={}
var voices=[]
var next_voice=0
var muted=false

var background=1.
var effects=1.
var speech=AudioStreamPlayer.new()

func _ready():
	add_child(speech)
	for j in 18:
		var player=AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)

func clip(key,repeat=false):
	var path="res://generated/"+key+".pcm"
	var cache=key+str(repeat)
	if clips.has(cache):return clips[cache]
	if key=="wind":
		var wind=load("res://audio/wind.wav").duplicate()
		wind.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wind.loop_end=roundi(wind.get_length()*wind.mix_rate)
		clips[cache]=wind
		return wind
	if key.begins_with("wood") or key.begins_with("leaves") or key=="creak":
		clips[cache]=load("res://audio/"+key+".ogg")
		return clips[cache]
	var stream=AudioStreamWAV.new()
	stream.data=FileAccess.get_file_as_bytes(path)
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=22050
	if repeat:
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		stream.loop_end=stream.data.size()/2
	clips[cache]=stream
	return stream

func play(key,gain=1.,pitch=1.):
	if muted:return
	var p=voices[next_voice]
	next_voice=(next_voice+1)%voices.size()
	p.stream=clip(key)
	set_gain(p,gain,effects)
	p.pitch_scale=pitch
	p.play()

func loop(key,gain):
	if muted:return
	if not loops.has(key):
		var player=AudioStreamPlayer.new()
		add_child(player)
		player.stream=clip(key,true)
		player.volume_db=-65
		player.play()
		loops[key]=player
	set_gain(loops[key],gain,background)

func set_gain(player,gain,bus):
	player.set_meta("gain",gain)
	player.volume_db=linear_to_db(maxf(.00001,gain*bus))

func levels(ambient,sounds):
	background=ambient
	effects=sounds
	for p in voices:set_gain(p,p.get_meta("gain",1.),sounds)
	for p in loops.values():set_gain(p,p.get_meta("gain",1.),ambient)

func voice(lang,key,i):
	speech.stream=load("res://audio/%s_%s_%d.wav"%[lang,key,i])
	speech.volume_db=-2.
	speech.play()
	return speech.stream.get_length()

func stop_all():
	speech.stop()
	for p in loops.values():
		p.stop()
		p.queue_free()
	loops.clear()
	for p in voices:p.stop()

func pause(value):
	speech.stream_paused=value
	for p in loops.values():p.stream_paused=value
	for p in voices:p.stream_paused=value

func volume(value):
	AudioServer.set_bus_volume_db(0,linear_to_db(max(value,.00001)))

func _exit_tree():
	for player in voices+loops.values()+[speech]:
		if is_instance_valid(player):
			player.stop()
			player.stream=null
	clips.clear()
