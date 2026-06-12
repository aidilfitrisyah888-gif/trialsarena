extends Control

var is_starting = false
var sound_open = false
var bahasa_open = false
var skin_terpilih = "" # Menyimpan nama skin yang sedang diklik

func _ready() -> void:
	# Sembunyikan semua menu saat awal
	$PopupLayer/SettingsMenu.visible = false
	$PopupLayer/SettingsMenu/Control2/VBoxContainer/SoundContent.visible = false
	$PopupLayer/SettingsMenu/Control2/VBoxContainer/BahasaContent.visible = false
	$PopupLayer/Control/SkinMenu.visible = false
	
	# Set teks awal Label preview (Label2 di strukturmu)
	$PopupLayer/Control/SkinMenu/VBoxContainer/LabelNamaSkin.text = "PILIH KARAKTER..."
	
	update_ui_language(true)
	update_sprite_lobby()
	
	# Pastikan data terakhir sudah di-load dari file
	Global.load_data() 
	
	# Update tampilan UI Lobby sesuai bahasa yang tersimpan
	if Global.bahasa_aktif == "id":
		update_ui_language(true)
	else:
		update_ui_language(false)
# --- FUNGSI BARU: SISTEM SKIN ---

func _pilih_skin(nama_skin: String):
	skin_terpilih = nama_skin
	var is_indo = Global.bahasa_aktif == "id"
	update_ui_language(is_indo)

func _on_btn_rabbot_pressed() -> void:
	_pilih_skin("Rabbot")

func _on_btn_baron_pressed() -> void:
	_pilih_skin("Baron")

func _on_btn_ronipostor_pressed() -> void:
	_pilih_skin("Ronipostor")

func _on_btn_dagon_pressed() -> void:
	_pilih_skin("Dagon")

func _on_btn_robert_pressed() -> void:
	_pilih_skin("Robert")

func _on_btn_daki_pressed() -> void:
	_pilih_skin("Daki")

func _on_btn_pakai_pressed():
	if skin_terpilih != "":
		# Poin 1: Pastikan skin masuk ke Global agar bisa ganti-ganti terus
		Global.skin_aktif = skin_terpilih 
		Global.save_data() # Simpan ke file .dat agar permanen
		update_sprite_lobby() # Update visual lobby seketika
		
		var is_indo = ($PopupLayer/Control/SkinMenu/VBoxContainer/Control2/LabelJudulSkin.text == "KOLEKSI SKIN")
		update_ui_language(is_indo)
	else:
		if $PopupLayer/Control/SkinMenu/VBoxContainer/Control2/LabelJudulSkin.text == "KOLEKSI SKIN":
			$PopupLayer/Control/SkinMenu/VBoxContainer/LabelNamaSkin.text = "PILIH DULU"
		else: 
			$PopupLayer/Control/SkinMenu/VBoxContainer/LabelNamaSkin.text = "CHOOSE FIRST"
	

func _on_btn_close_skin_pressed() -> void:
	$PopupLayer/Control/SkinMenu.visible = false

# --- FUNGSI LAMA (TETAP DIPERTAHANKAN) ---

func _on_btn_keluar_pressed() -> void:
	get_tree().quit()

func _on_btn_settings_pressed():
	$TransitionLayer/AnimationPlayer.play("fade_to_settings")
	await get_tree().create_timer(0.4).timeout
	$PopupLayer/SettingsMenu.visible = true
	Global.load_data() # Pastikan data terbaru di-load dulu
	sync_settings_sliders()   # 2. Baru geser titik slidernya

func _on_btn_sound_pressed():
	sound_open = !sound_open
	bahasa_open = false
	$PopupLayer/SettingsMenu/Control2/VBoxContainer/SoundContent.visible = sound_open
	$PopupLayer/SettingsMenu/Control2/VBoxContainer/BahasaContent.visible = false

func _on_btn_bahasa_pressed():
	bahasa_open = !bahasa_open
	sound_open = false
	$PopupLayer/SettingsMenu/Control2/VBoxContainer/SoundContent.visible = sound_open
	$PopupLayer/SettingsMenu/Control2/VBoxContainer/BahasaContent.visible = bahasa_open

func _on_btn_close_settings_pressed() -> void:
	$PopupLayer/SettingsMenu.visible = false
	sound_open = false
	bahasa_open = false

func _on_btn_indo_pressed() -> void:
	Global.bahasa_aktif = "id" # Simpan pilihan ke Global
	update_ui_language(true)
	Global.save_data() # <--- Tambahkan ini
	_on_btn_close_settings_pressed()

func _on_btn_english_pressed() -> void:
	Global.bahasa_aktif = "en" # Simpan pilihan ke Global
	update_ui_language(false)
	Global.save_data() # <--- Tambahkan ini
	_on_btn_close_settings_pressed()

func update_ui_language(is_indonesia: bool):
	if is_indonesia:
		# --- BAHASA INDONESIA ---
		$VBoxContainer/LabelStatus.text = "KETUK UNTUK MAIN"
		$PopupLayer/Control/SkinMenu/VBoxContainer/Control2/LabelJudulSkin.text = "KOLEKSI SKIN"
		$PopupLayer/SettingsMenu/Control2/VBoxContainer/BtnSound/JudulSound.text = "SUARA"
		$PopupLayer/SettingsMenu/Control2/VBoxContainer/SoundContent/HBoxM/Label.text = "SUARA LATAR"
		$PopupLayer/SettingsMenu/Control2/VBoxContainer/SoundContent/HBoxE/Label.text = "SUARA EFEK"
		$PopupLayer/SettingsMenu/Control2/VBoxContainer/BtnBahasa/JudulBahasa.text = "BAHASA"
		$PopupLayer/SettingsMenu/Control2/VBoxContainer/BtnReset/JudulReset.text = "ATUR ULANG KEMAJUAN"
		# Update Label Nama (ID)
		if skin_terpilih == "":
			$PopupLayer/Control/SkinMenu/VBoxContainer/LabelNamaSkin.text = "PILIH KARAKTER..."
		else:
			$PopupLayer/Control/SkinMenu/VBoxContainer/LabelNamaSkin.text = "Nama: " + skin_terpilih
			$PopupLayer/Control/SkinMenu/VBoxContainer/LabelNamaSkin.modulate = Color.GRAY
		
		# Update Tombol Pakai (ID)
		if skin_terpilih != "" and skin_terpilih == Global.skin_aktif:
			$PopupLayer/Control/SkinMenu/VBoxContainer/BtnPakai.text = "DIGUNAKAN"
		else:
			$PopupLayer/Control/SkinMenu/VBoxContainer/BtnPakai.text = "PAKAI SKIN"

	else:
		# --- BAHASA INGGRIS ---
		$VBoxContainer/LabelStatus.text = "TAP TO PLAY"
		$PopupLayer/Control/SkinMenu/VBoxContainer/Control2/LabelJudulSkin.text = "SKIN COLLECTION"
		$PopupLayer/SettingsMenu/Control2/VBoxContainer/BtnSound/JudulSound.text = "SOUND"
		$PopupLayer/SettingsMenu/Control2/VBoxContainer/SoundContent/HBoxM/Label.text = "SOUND BACKGROUND"
		$PopupLayer/SettingsMenu/Control2/VBoxContainer/SoundContent/HBoxE/Label.text = "SOUND EFFECT"
		$PopupLayer/SettingsMenu/Control2/VBoxContainer/BtnBahasa/JudulBahasa.text = "LANGUAGE"
		$PopupLayer/SettingsMenu/Control2/VBoxContainer/BtnReset/JudulReset.text = "RESET PROGRESS"
		# Update Label Nama (EN)
		if skin_terpilih == "":
			$PopupLayer/Control/SkinMenu/VBoxContainer/LabelNamaSkin.text = "CHOOSE CHARACTER..."
		else:
			$PopupLayer/Control/SkinMenu/VBoxContainer/LabelNamaSkin.text = "Name: " + skin_terpilih
			$PopupLayer/Control/SkinMenu/VBoxContainer/LabelNamaSkin.modulate = Color.GRAY
			
		# Update Tombol Pakai (EN)
		if skin_terpilih != "" and skin_terpilih == Global.skin_aktif:
			$PopupLayer/Control/SkinMenu/VBoxContainer/BtnPakai.text = "EQUIPPED"
		else:
			$PopupLayer/Control/SkinMenu/VBoxContainer/BtnPakai.text = "USE SKIN"
			
		# TAMBAHKAN LOGIKA KHUSUS TOMBOL PAKAI DI SINI
		if skin_terpilih != "" and skin_terpilih == Global.skin_aktif:
			$PopupLayer/Control/SkinMenu/VBoxContainer/BtnPakai.text = "DIGUNAKAN" if is_indonesia else "EQUIPPED"
		else:
			$PopupLayer/Control/SkinMenu/VBoxContainer/BtnPakai.text = "PAKAI SKIN" if is_indonesia else "USE SKIN"

func _on_btn_lemari_pressed() -> void:
	$TransitionLayer/AnimationPlayer.play("fade_to_settings")
	await get_tree().create_timer(0.4).timeout
	$PopupLayer/SettingsMenu.visible = false
	$PopupLayer/Control/SkinMenu.visible = true

func _on_btn_start_pressed() -> void:
	if is_starting: return 
	
	# --- PERBAIKAN DI SINI ---
	# Hapus baris Global.posisi_spawn_terakhir = Vector2.ZERO
	# Biarkan Global menggunakan posisi terakhir yang di-load saat game start
	
	is_starting = true
	$VBoxContainer/LabelStatus.visible = false
	
	# Ambil nama skin dari Global ("Rabbot" atau "Baron")
	var s_nama = Global.skin_aktif 
	
	# Mainkan animasi walk sesuai skin yang sedang aktif
	# Misal jika Baron, dia akan memutar "Baron_walk"
	$Marker2D/AnimatedSprite2D.play(s_nama + "_walk")
	
	# Gerakkan karakter ke arah pintu
	var tween = create_tween()
	var target_position = Vector2(951, $Marker2D/AnimatedSprite2D.position.y) 
	tween.tween_property($Marker2D/AnimatedSprite2D, "position", target_position, 1.6)
	
	await tween.finished
	$TransitionLayer/AnimationPlayer.play("fade_to_black")
	await $TransitionLayer/AnimationPlayer.animation_finished # Tunggu sampai animasi beres
	get_tree().change_scene_to_file("res://chapter_1.tscn")
	 
func update_sprite_lobby():
	var s_nama = Global.skin_aktif
	var animated_sprite = $Marker2D/AnimatedSprite2D
	if animated_sprite:
		# Sesuaikan dengan pola in-game agar konsisten
		animated_sprite.play("walk_" + s_nama)
	else:
		print("Error: Node AnimatedSprite2D tidak ditemukan!")

# Fungsi untuk Slider Musik
func _on_slider_music_value_changed(value: float) -> void:
	Global.vol_music = value # Simpan ke variabel global
	Global.save_data() # Simpan ke file agar tidak hilang saat tutup game
	# 1. CEK APAKAH BUS ADA (Penting agar tidak error)
	var bus_index = AudioServer.get_bus_index("Music")
	
	if bus_index == -1:
		print("Error: Bus 'Music' tidak ditemukan! Buat dulu di tab Audio bawah.")
		return

	# 2. KONVERSI (Langsung pakai variabel volume_persen)
	var volume_persen = value / 100.0
	var volume_db = linear_to_db(volume_persen)
	
	# 3. TERAPKAN VOLUME
	AudioServer.set_bus_volume_db(bus_index, volume_db)
	
	# 4. MUTE OTOMATIS (Biar tidak ada suara desis saat 0%)
	AudioServer.set_bus_mute(bus_index, value <= 0)

	# Debug untuk cek di console
	# print("Volume Musik: ", value, "%")

func _on_slider_sfx_value_changed(value: float) -> void:
	Global.vol_sfx = value # <-- Tadi tertulis vol_music, sudah diperbaiki ke vol_sfx
	Global.save_data() # Simpan ke file agar tidak hilang saat tutup game
	var bus_index = AudioServer.get_bus_index("SFX")
	
	if bus_index == -1:
		print("Error: Bus 'Music' tidak ditemukan! Buat dulu di tab Audio bawah.")
		return

	# 2. KONVERSI (Langsung pakai variabel volume_persen)
	var volume_persen = value / 100.0
	var volume_db = linear_to_db(volume_persen)
	
	# 3. TERAPKAN VOLUME
	AudioServer.set_bus_volume_db(bus_index, volume_db)
	
	# 4. MUTE OTOMATIS (Biar tidak ada suara desis saat 0%)
	AudioServer.set_bus_mute(bus_index, value <= 0)
	


func _on_btn_reset_pressed() -> void:
	# Kembalikan semua ke nilai awal
	Global.level_saat_ini = 1
	Global.posisi_spawn_terakhir = Vector2.ZERO
	Global.sudah_baca_tutorial = false
	
	# Hapus file save-an di memori
	if FileAccess.file_exists(Global.SAVE_PATH):
		DirAccess.remove_absolute(Global.SAVE_PATH)
	
	# Opsional: Munculkan notifikasi "Reset Berhasil"
	
	# 2. TAMPILKAN NOTIFIKASI TEKS
	var notif = $PopupLayer/SettingsMenu/Control2/VBoxContainer/BtnReset/LabelNotifReset
	
	# Set teks sesuai bahasa aktif (Opsional jika kamu pakai sistem bahasa)
	if $VBoxContainer/LabelStatus.text == "KETUK UNTUK MAIN":
		notif.text = "KEMAJUAN BERHASIL DI-RESET!"
	else:
		notif.text = "PROGRESS SUCCESSFULLY RESET!"
		
	notif.modulate.a = 1.0 # Pastikan transparan kembali ke penuh
	notif.visible = true # Munculkan teks
	
	# 3. TUNGGU 2 DETIK LALU SEMBUNYIKAN LAGI
	var tween = create_tween()
	tween.tween_interval(1.5) # Tunggu sebentar agar pemain sempat baca
	tween.tween_property(notif, "modulate:a", 0.0, 0.5) # Memudar selama 0.5 detik
	
	await tween.finished
	notif.visible = false

func _on_btn_story_pressed() -> void:
	# Simpan bahasa sebelum pindah agar tidak reset
	Global.save_data()
	# Pindah ke scene video
	get_tree().change_scene_to_file("res://cutscene_player.tscn")

func sync_settings_sliders():
	# Gunakan jalur lengkap ke slidernya
	var slider_music = $PopupLayer/SettingsMenu/Control2/VBoxContainer/SoundContent/HBoxM/Control/SliderMusic
	var slider_sfx = $PopupLayer/SettingsMenu/Control2/VBoxContainer/SoundContent/HBoxE/Control/SliderSFX
	
	if slider_music:
		slider_music.value = Global.vol_music
	if slider_sfx:
		slider_sfx.value = Global.vol_sfx
