extends Node

var clips={}
var loops={}
var voices=[]
var next_voice=0
var muted=false

func _ready():
	for j in 18:
		var player=AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)

func clip(key,repeat=false):
	var path="res://generated/"+key+".pcm"
	var cache=key+str(repeat)
	if clips.has(cache):return clips[cache]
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
	p.volume_db=linear_to_db(max(.001,gain))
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
	loops[key].volume_db=linear_to_db(max(.001,gain))

func stop_all():
	for p in loops.values():
		p.stop()
		p.queue_free()
	loops.clear()
	for p in voices:p.stop()

func pause(value):
	for p in loops.values():p.stream_paused=value
	for p in voices:p.stream_paused=value

func volume(value):
	AudioServer.set_bus_volume_db(0,linear_to_db(max(value,.00001)))

func _exit_tree():
	for player in voices+loops.values():
		if is_instance_valid(player):
			player.stop()
			player.stream=null
	clips.clear()
