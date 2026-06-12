extends CanvasLayer

var sound_open = false
var bahasa_open = false

func _ready():
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Hubungkan dengan data Global agar sinkron saat game pertama kali jalan
	sync_language_with_global()

func sync_language_with_global():
	if Global.bahasa_aktif == "id":
		update_ui_pause_language(true)
	else:
		update_ui_pause_language(false)
		
func _input(event):
	# 1. Cek apakah tombol yang ditekan adalah Esc
	if event.is_action_pressed("ui_cancel"):
		
		# 2. Ambil nama scene yang sedang aktif sekarang
		var current_scene_name = get_tree().current_scene.name
		
		# 3. Daftar scene yang DILARANG memunculkan Pause Menu
		# Pastikan nama di sini PERSIS sama dengan nama Node Root di scene tersebut
		var dilarang = ["Lobby", "IntroScene"]
		
		if current_scene_name in dilarang:
			print("Pause Menu dilarang di scene: ", current_scene_name)
			return # Berhenti di sini, jangan lanjut ke toggle_pause()
			
		# 4. Jika tidak dilarang, jalankan pause seperti biasa
		toggle_pause()

func toggle_pause():
	var pause_state = !get_tree().paused
	get_tree().paused = pause_state
	visible = pause_state
	
	# SETIAP KALI MENU MUNCUL, UPDATE BAHASANYA
	if visible:
		update_ui_pause_language(Global.bahasa_aktif == "id")
		sync_sliders() # Panggil fungsi sync agar titik slider pindah ke posisi terakhir

# --- LOGIKA TOMBOL ---

func _on_resume_btn_pressed():
	print("Tombol Resume ditekan!") # Muncul di Output bawah jika berhasil
	toggle_pause() # Tutup menu dan lanjut main

func _on_restart_btn_pressed():
	# 1. Lepas status pause agar game tidak beku di level baru
	get_tree().paused = false 
	
	hide()
	
	# 2. Reset data Global ke Level 1 (Agar tidak muncul tutorial)
	Global.level_saat_ini = 1
	Global.posisi_spawn_terakhir = Vector2.ZERO # Kembali ke titik awal map
	Global.sudah_baca_tutorial = true # KUNCINYA DI SINI: Set true agar tutorial dianggap sudah lewat
	
	# 3. Pindah ke Scene Level 1
	get_tree().change_scene_to_file("res://chapter_1.tscn")

func _on_menu_btn_pressed():
	get_tree().paused = false
	hide()
	# Kembali ke lobby utama
	get_tree().change_scene_to_file("res://Lobby.tscn")

func _on_btn_sound_pressed() -> void:
	sound_open = !sound_open
	bahasa_open = false
	# Sesuaikan nama node "SoundContent" dan "BahasaContent" dengan hirarki Anda
	$PanelContainer/Control/VBoxContainer/Control3/SoundContent.visible = sound_open
	$PanelContainer/Control/VBoxContainer/Control4/BahasaContent.visible = false

func _on_btn_bahasa_pressed() -> void:
	bahasa_open = !bahasa_open
	sound_open = false
	$PanelContainer/Control/VBoxContainer/Control3/SoundContent.visible = false
	$PanelContainer/Control/VBoxContainer/Control4/BahasaContent.visible = bahasa_open

func _on_btn_indo_pressed() -> void:
	Global.bahasa_aktif = "id"
	Global.save_data() # JANGAN LUPA INI
	update_ui_pause_language(true)

func _on_btn_english_pressed() -> void:
	Global.bahasa_aktif = "en"
	Global.save_data() # JANGAN LUPA INI
	update_ui_pause_language(false)

func update_ui_pause_language(is_indonesia: bool):
	if is_indonesia:
		$PanelContainer/Control3/ResumeBtn/Label.text = "LANJUTKAN PERMAINAN"
		$PanelContainer/Control4/RestartBtn/Label.text = "MULAI ULANG LEVEL"
		$PanelContainer/Control5/MenuBtn/Label.text = "KEMBALI KE MENU"
		$PanelContainer/Control/VBoxContainer/Control/BtnSound/JudulSound.text = "SUARA"
		$PanelContainer/Control/VBoxContainer/Control3/SoundContent/HBoxM/Label.text = "SUARA LATAR"
		$PanelContainer/Control/VBoxContainer/Control3/SoundContent/HBoxE/Label.text = "SUARA EFEK"
		$PanelContainer/Control/VBoxContainer/Control2/BtnBahasa/JudulBahasa.text = "BAHASA"
		$PanelContainer/Control2/Label.text = "MENU JEDA"
		# Tambahkan Label lainnya (SOUND, LANGUAGE, dll)
	else:
		$PanelContainer/Control3/ResumeBtn/Label.text = "RESUME GAME"
		$PanelContainer/Control4/RestartBtn/Label.text = "RESTART LEVEL"
		$PanelContainer/Control5/MenuBtn/Label.text = "BACK TO MENU"
		$PanelContainer/Control/VBoxContainer/Control/BtnSound/JudulSound.text = "SOUND"
		$PanelContainer/Control/VBoxContainer/Control3/SoundContent/HBoxM/Label.text = "SOUND BACKGROUND"
		$PanelContainer/Control/VBoxContainer/Control3/SoundContent/HBoxE/Label.text = "SOUND EFFECT"
		$PanelContainer/Control/VBoxContainer/Control2/BtnBahasa/JudulBahasa.text = "LANGUAGE"
		$PanelContainer/Control2/Label.text = "PAUSE MENU"
		
		# Cari tombol skip di scene utama melalui Player atau root
	var btn_skip = get_tree().current_scene.find_child("BtnSkip", true)
	if btn_skip:
		if is_indonesia:
			btn_skip.text = "LEWATI TUTORIAL"
		else:
			btn_skip.text = "SKIP TUTORIAL"

	# 2. Update Label Level In-Game (Mencari Player untuk memanggil fungsi update teksnya)
	var player = get_tree().current_scene.find_child("Player", true)
	if player and player.has_method("update_label_level_ingame"):
		player.update_label_level_ingame()

func _on_slider_music_value_changed(value: float) -> void:
	Global.vol_music = value # Simpan ke variabel
	Global.save_data() # Simpan ke file agar tidak hilang saat tutup game
	var bus_index = AudioServer.get_bus_index("Music")
	if bus_index != -1:
		var volume_db = linear_to_db(value / 100.0)
		AudioServer.set_bus_volume_db(bus_index, volume_db)
		AudioServer.set_bus_mute(bus_index, value <= 0)

func _on_slider_sfx_value_changed(value: float) -> void:
	Global.vol_sfx = value # <-- Tadi tertulis vol_music, sudah diperbaiki ke vol_sfx
	Global.save_data() # Simpan ke file agar tidak hilang saat tutup game
	var bus_index = AudioServer.get_bus_index("SFX")
	if bus_index != -1:
		var volume_db = linear_to_db(value / 100.0)
		AudioServer.set_bus_volume_db(bus_index, volume_db)
		AudioServer.set_bus_mute(bus_index, value <= 0)

func sync_sliders():
	# Ambil node slider (sesuaikan jalurnya dengan punyamu)
	var slider_music = $PanelContainer/Control/VBoxContainer/Control3/SoundContent/HBoxM/Control/SliderMusic
	var slider_sfx = $PanelContainer/Control/VBoxContainer/Control3/SoundContent/HBoxE/Control/SliderSFX
	
	if slider_music:
		slider_music.value = Global.vol_music
	if slider_sfx:
		slider_sfx.value = Global.vol_sfx
