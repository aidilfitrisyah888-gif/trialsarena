extends Control

@onready var btn_skip = $VideoStreamPlayer/BtnSkip

func _ready():
	if Global.bahasa_aktif == "en":
		btn_skip.text = "SKIP CUTSCENE"
	else:
		btn_skip.text = "LEWATI ADEGAN"
	# Sembunyikan tombol skip dulu
	btn_skip.hide()
	
	$VideoStreamPlayer.stop()
	
	# Mulai dengan layar hitam
	$BlackOverlay.show()
	
	# Jalankan animasi layar hitam memudar
	$AnimationPlayer.play("start_cutscene")
	
	# Tunggu animasi selesai
	await $AnimationPlayer.animation_finished
	
	# Hilangkan overlay hitam
	$BlackOverlay.hide()
	
	# Munculkan tombol skip
	btn_skip.show()
	
	$VideoStreamPlayer.play()
	$VideoStreamPlayer.finished.connect(_on_video_finished)

func _process(delta):
	# Efek teks/tombol berkedip halus
	if btn_skip.visible:
		btn_skip.modulate.a = abs(sin(Time.get_ticks_msec() * 0.0025))

func _on_video_finished():
	$BlackOverlay.show()
	$AnimationPlayer.play_backwards("start_cutscene")
	await $AnimationPlayer.animation_finished
	get_tree().change_scene_to_file("res://Lobby.tscn")

func _on_btn_skip_pressed():
	$VideoStreamPlayer.stop()
	
	# Putus koneksi agar tidak dobel
	if $VideoStreamPlayer.finished.is_connected(_on_video_finished):
		$VideoStreamPlayer.finished.disconnect(_on_video_finished)
	
	_on_video_finished()
