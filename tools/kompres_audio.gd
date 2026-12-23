extends SceneTree
## Memasang audio_v2/{sfx,music}/*.wav ke game/audio/*.res sebagai QOA (seperlima PCM). Tanpa impor editor; game memuatnya dengan load().
## audio_v2/lagu/*.ogg (tools/pasang_lagu.py) dipasang terakhir, jadi menang atas lagu bernama sama di music/.
## ./run.sh headless -s "$PWD/tools/kompres_audio.gd" [-- awalan]
const FRAME := 5120   # sampel per bingkai QOA
func _initialize() -> void:
	var src := ProjectSettings.globalize_path("res://").path_join("../audio_v2").simplify_path()
	var pre := "" if OS.get_cmdline_user_args().is_empty() else OS.get_cmdline_user_args()[0]
	var tmp := OS.get_user_data_dir().path_join("kompres_%d.wav" % OS.get_process_id())
	var n := 0
	for d in ["sfx", "music"]:
		for f in DirAccess.get_files_at(src.path_join(d)):
			if f.get_extension() != "wav" or not f.begins_with(pre): continue
			var path := src.path_join(d).path_join(f)
			var end := 0
			if f.ends_with("_loop.wav") or f.begins_with("music_"):
				# Bingkai pertama QOA tersandi tanpa riwayat dan berdetik kecil. Awal lagu disalin ke ujung, lalu putaran kembali ke bingkai kedua.
				var pcm := AudioStreamWAV.load_from_file(path)
				var w := 4 if pcm.stereo else 2
				end = pcm.data.size() / w + FRAME
				pcm.data = pcm.data + pcm.data.slice(0, FRAME * 2 * w)   # satu bingkai lebih: interpolasi membaca melewati ujung
				pcm.save_to_wav(tmp)
				path = tmp
			var s := AudioStreamWAV.load_from_file(path, {"compress/mode": 2})
			if end > 0:
				s.loop_mode = AudioStreamWAV.LOOP_FORWARD
				s.loop_begin = FRAME
				s.loop_end = end
			if ResourceSaver.save(s, "res://audio/%s.res" % f.get_basename()) != OK: push_error("gagal: " + f)
			else: n += 1
	DirAccess.remove_absolute(tmp)
	for f in DirAccess.get_files_at(src.path_join("lagu")):
		if f.get_extension() != "ogg" or not f.begins_with(pre): continue
		var s := AudioStreamOggVorbis.load_from_file(src.path_join("lagu").path_join(f))
		s.loop = f.begins_with("music_")
		if ResourceSaver.save(s, "res://audio/%s.res" % f.get_basename()) != OK: push_error("gagal: " + f)
		else: n += 1
	print("%d berkas terpasang" % n)
	quit()
