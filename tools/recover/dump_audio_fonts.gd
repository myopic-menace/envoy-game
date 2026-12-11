extends SceneTree
func _init():
	var out := "/tmp/recovered/"
	DirAccess.make_dir_recursive_absolute(out + "audio")
	DirAccess.make_dir_recursive_absolute(out + "font")
	ProjectSettings.save_custom(out + "project.godot")
	for d in ["audio", "font"]:
		for f in DirAccess.get_files_at("res://" + d):
			if not f.ends_with(".import"): continue
			var src: String = d + "/" + f.trim_suffix(".import")
			var r = load("res://" + src)
			if r is AudioStreamWAV:
				print(src, " wav fmt=", r.format, " err=", r.save_to_wav(out + src))
			elif r is AudioStreamOggVorbis:
				var ps: OggPacketSequence = r.packet_sequence
				var fa := FileAccess.open(out + src + ".pk", FileAccess.WRITE)
				var pages = ps.packet_data
				var gr = ps.granule_positions
				fa.store_32(pages.size())
				for i in pages.size():
					fa.store_64(gr[i])
					fa.store_32(pages[i].size())
					for p in pages[i]:
						fa.store_32(p.size()); fa.store_buffer(p)
				fa.close()
				print(src, " ogg pages=", pages.size(), " loop=", r.loop)
			elif r is FontFile:
				var fb := FileAccess.open(out + src, FileAccess.WRITE); fb.store_buffer(r.data); fb.close()
				print(src, " font bytes=", r.data.size())
			else:
				print("?? ", src, r)
	quit()
