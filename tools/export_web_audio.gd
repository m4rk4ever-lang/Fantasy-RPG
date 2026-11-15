extends SceneTree
## Writes every sound of the procedural bank to assets/audio/web/<id>.wav, so the web build can play
## them through the browser's own Web Audio (works in Safari). Run: godot --headless -s tools/export_web_audio.gd
func _initialize() -> void:
	var bank := SoundBank.new()
	bank.generate()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/audio/web"))
	var n: int = 0
	for id: String in bank.streams:
		var s: AudioStream = bank.streams[id]
		if s is AudioStreamWAV:
			(s as AudioStreamWAV).save_to_wav(ProjectSettings.globalize_path("res://assets/audio/web/%s.wav" % id))
			n += 1
	for i: int in bank.pad_chords.size():
		(bank.pad_chords[i] as AudioStreamWAV).save_to_wav(ProjectSettings.globalize_path("res://assets/audio/web/pad_%d.wav" % i))
		n += 1
	print("wrote ", n, " wav files")
	quit()
