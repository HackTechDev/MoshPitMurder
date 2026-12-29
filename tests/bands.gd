extends "sprites.gd"
func put(folder: String, text: String) -> void:
	var f := FileAccess.open(folder.path_join("bands.json"),FileAccess.WRITE); f.store_string(text); f.close()
# MP3 muet : trames MPEG-1 Layer III, 128 kb/s, 44,1 kHz (417 octets, 26 ms).
func mp3(path: String, seconds: float) -> void:
	var frame := PackedByteArray([0xFF,0xFB,0x90,0x00]); frame.resize(417); var data := PackedByteArray()
	for i in int(seconds*44100/1152): data.append_array(frame)
	var f := FileAccess.open(path,FileAccess.WRITE); f.store_buffer(data); f.close()
func _initialize() -> void:
	var am = root.get_node("AudioManager"); var cm := root.get_node("ConcertManager")
	var dir := output_path("bands_test"); DirAccess.make_dir_recursive_absolute(dir.path_join("live"))
	mp3(dir.path_join("a.mp3"),100.0); mp3(dir.path_join("live/b.mp3"),20.0); mp3(output_path("dehors.mp3"),20.0)
	put(dir,'{"groupes":[{"name":"A","style":"Doom","chansons":[{"fichier":"a.mp3","titre":"Alpha","duree":25,"energie":7},"absent.mp3"]},{"nom":"B","chansons":["live/b.mp3","../dehors.mp3"]},{"nom":"C"},7]}')
	var l := BandLibrary.read(dir)
	ok("deux chansons", l.songs.size()==2 and absf(l.songs[0].stream.get_length()-100)<1 and l.songs[1].stream.loop, l.songs.size())
	ok("style, et ancien champ « nom »", l.songs[0].style=="Doom" and l.songs[1].band=="B" and l.songs[1].style=="")
	ok("titre, groupe, durée et énergie", l.songs[0].title=="Alpha" and l.songs[0].band=="A" and l.songs[0].duration==25.0 and l.songs[0].energy==1.0 and l.songs[1].title=="B" and l.songs[1].duration==0.0)
	ok("fichier absent, hors du dossier et groupes mal écrits signalés", l.problems.size()==4, l.problems)
	for bad in ["{","[]","{}",'{"groupes":3}']: put(dir,bad); l=BandLibrary.read(dir); ok("JSON refusé : "+bad, l.songs.is_empty() and l.problems.size()==1, l.problems)
	ok("sans dossier : rien à signaler", BandLibrary.read(dir.path_join("rien")).problems.is_empty())
	am._load_songs(dir.path_join("rien")); ok("secours : morceaux intégrés", am._songs.size()==10 and am._songs[0].stream==am.BANK.bands[0].clips[0])
	var membre: Node = load("res://scenes/level/band_member.tscn").instantiate(); var looks: Array = membre.looks; membre.free(); ok("un dessin par groupe intégré", am.BANK.bands.map(func(b): return looks.map(func(l): return l.matches(b.style)).find(true))==[-1,1,2,0])
	var passages := {}; am._song=null
	for i in 8: var s: SongInfo = am._choose_song(); passages[s.band]=passages.get(s.band,0)+1; ok("extrait depuis le début", s.resume_position==0.0) if i==7 else null
	ok("chacun deux fois par concert", passages.values()==[2,2,2,2], passages); ok("doom calme", am._songs.filter(func(x): return x.style=="Funeral doom").all(func(x): return x.energy==0.2))
	put(dir,'{"groupes":[{"nom":"A","chansons":["a.mp3"]}]}'); am._load_songs(dir); am._song=null
	change_scene_to_file("res://scenes/level/level.tscn"); await load_level(); cm._time_left=1e9
	ok("joue la chanson du dossier", am._music.playing and am._music.stream==am._songs[0].stream and am._music.stream is AudioStreamMP3)
	am._music.stop(); am._song.resume_position=40.0; cm._song_playing=false; cm._time_left=0.0; await wait(3)
	ok("reprend où elle s'était arrêtée", am._music.playing and am._song.resume_position==40.0 and am._music.get_playback_position()>=39.9, am._music.get_playback_position())
	am._music.stop(); am._song.resume_position=80.0; cm._song_playing=false; cm._time_left=0.0; await wait(3)
	ok("fin trop proche : recommence", am._music.playing and am._song.resume_position==0.0 and am._music.get_playback_position()<30.0)
	# trois groupes : un autre à chaque morceau, chacun reprend où il s'était arrêté
	put(dir,'{"groupes":[{"name":"A","style":"Doom","chansons":["a.mp3"]},{"name":"B","chansons":["a.mp3","a.mp3"]},{"name":"C","chansons":["a.mp3"]}]}'); am._load_songs(dir); am._song=null; var suite := []; var pos := {}; var ok_pos := true
	var alterne := true; var toutes := true
	for tirage in 100:
		am._playlist.clear(); am._lineup.clear(); am._song=null; suite.clear(); var jouees := {}
		for i in 9:
			var s: SongInfo = am._choose_song(); suite.append(s.band); jouees[s]=1; ok_pos=ok_pos and s.resume_position==pos.get(s,0.0); s.resume_position+=40.0 if s.resume_position<40.0 else -40.0; pos[s]=s.resume_position
		alterne=alterne and range(8).all(func(i): return suite[i]!=suite[i+1]); toutes=toutes and jouees.size()==4
	ok("jamais deux fois le même groupe de suite", alterne, suite); ok("toutes les chansons passent", toutes); ok("chacune reprend où elle s'était arrêtée", ok_pos)
	ok("annonce", am._songs[0].get_announcement()=="A - A (Doom)" and am._songs[1].get_announcement()=="B - A", am._songs[0].get_announcement())
	quit()
