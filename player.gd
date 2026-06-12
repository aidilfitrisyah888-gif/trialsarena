extends CharacterBody2D

const SPEED = 125.0
const JUMP_VELOCITY = -317.0
const MAP_WIDTH = 1152.0 # Lebar map kamu

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var can_move = true
var transitioning = false
var lubang_kiri_jebol = false
var lubang_kanan_jebol = false
var jebakan_sudah_aktif = false
var jebakan_biasa_aktif = false
var sedang_di_dalam_area_jebakan = false
var is_spawning = true # Tambahkan ini di bagian paling atas script (di bawah var can_move)
# --- VARIABEL TUTORIAL MULTI-BAHASA ---
var tutorial_data = {
	"id": [
		"Halo pemain!, Selamat datang di Game Trials Arena",
		"Tekan A atau (←) untuk jalan ke kiri.",
		"Tekan D atau (→) untuk jalan ke kanan.",
		"Tekan Spasi untuk loncat.",
		"Tekan Esc untuk masuk ke pengaturan.",
		"Hati-hati dengan lubang yang tiba tiba muncul!",
		"Hati-hati juga dengan jebakan yang mematikan!",
		"Semoga berhasil!"
	],
	"en": [
		"Hello players!, Welcome to the Trials Arena Game",
		"Press A or (←) to move left.",
		"Press D or (→) to move right.",
		"Press Spacebar to jump.",
		"Press Esc to enter settings.",
		"Be careful of holes that suddenly appear!",
		"Be careful of the deadly traps too!",
		"Good luck!"
	]
}
var indeks_kalimat = 0
var tutorial_sedang_mengetik = false

func _ready():
	self.visible = false # Sembunyikan agar tidak terlihat 'melompat' saat pindah posisi
	is_spawning = true
	can_move = false
	set_physics_process(false)
	
	# Tunggu loading scene & posisi kamera internal siap
	await get_tree().process_frame
	
	print("Mencoba spawn di: ", Global.posisi_spawn_terakhir)
	
	# 1. ATUR POSISI PLAYER
	if Global.posisi_spawn_terakhir != Vector2.ZERO:
		global_position = Global.posisi_spawn_terakhir
		velocity = Vector2.ZERO
		print("Posisi Player SEKARANG: ", global_position)
	
	# 2. ATUR POSISI KAMERA
	var cam = get_viewport().get_camera_2d()
	if cam:
		# Gunakan match agar lebih bersih dibanding banyak elif
		match Global.level_saat_ini:
			9: cam.position.x = MAP_WIDTH * 8
			8: cam.position.x = MAP_WIDTH * 7
			7: cam.position.x = MAP_WIDTH * 6
			6: cam.position.x = MAP_WIDTH * 5
			5: cam.position.x = MAP_WIDTH * 4
			4: cam.position.x = MAP_WIDTH * 3
			3: cam.position.x = MAP_WIDTH * 2
			2: cam.position.x = MAP_WIDTH
			_: cam.position.x = 0.0 # Default Level 1
		
		print("Kamera dipasang di x: ", cam.position.x)
		
	# 3. FINISHER (Tunggu sebentar agar fisika stabil)
	await get_tree().create_timer(0.1).timeout
	
	self.visible = true
	velocity = Vector2.ZERO # Reset velocity sekali lagi sebelum main
	set_physics_process(true)
	is_spawning = false
	
	update_animations(0)
	
	# 4. CEK TUTORIAL
	if Global.sudah_baca_tutorial == false:
		mulai_tutorial()
	else:
		can_move = true
	var fisika_kiri = $"../../Physics_Lantai/TanahKiri"
	var fisika_kanan = $"../../Physics_Lantai/TanahKanan"
	
	# Setting Awal: Kiri bolong (disabled), Kanan padat (aktif)
	fisika_kiri.set_deferred("disabled", true)
	fisika_kanan.set_deferred("disabled", false)
	update_label_level_ingame() # Agar saat masuk level, teks langsung muncul
	setup_jebakan()
	
func _physics_process(delta):
	if not is_on_floor() and can_move:
		velocity.y += gravity * delta
	elif not can_move:
		velocity.y = 0 # Kunci karakter di udara/lantai saat loading

	var direction = 0
	if can_move:
		direction = Input.get_axis("ui_left", "ui_right")

	if direction != 0:
		velocity.x = direction * SPEED
		
		# LOGIKA SUARA JALAN
		if is_on_floor() and velocity.x != 0:
			if !$SfxWalk.playing: # Cek jika suara sedang TIDAK berputar
				$SfxWalk.pitch_scale = randf_range(0.8, 1.2)
				$SfxWalk.play()
		else:
			$SfxWalk.stop() # Berhenti jika di udara (lompat/jatuh)

	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		$SfxWalk.stop() # Berhenti jika diam

	if can_move and Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		$SfxJump.play()

	move_and_slide()
	update_animations(direction)
	proses_logika_jebakan_aktif()
	
func update_animations(direction):
	var sprite = $AnimatedSprite2D
	var skin = Global.skin_aktif
	
	var anim_name = ""
	if not is_on_floor():
		anim_name = "jump_" + skin
	elif direction != 0:
		anim_name = "walk_" + skin
		sprite.flip_h = direction < 0
	else:
		anim_name = "idle_" + skin
	
	# Pengecekan agar tidak error di konsol
	if sprite.sprite_frames.has_animation(anim_name):
		sprite.play(anim_name)
	else:
		print("PERINGATAN: Animasi tidak ditemukan: ", anim_name)
		# Tetap jalankan idle_Rabbot sebagai fallback kalau animasinya belum ada
		sprite.play("idle_Rabbot")

# ==============================
# LOGIKA MESIN KETIK (TUTORIAL)
# ==============================

func mulai_tutorial():
	var box = get_tree().current_scene.find_child("TutorialBox", true)
	var ui_anim = get_tree().current_scene.find_child("AnimationPlayer", true)
	var btn_skip = get_tree().current_scene.find_child("BtnSkip", true)
	
	if box:
		box.show()
		# Mulai animasi berkedip saat tutorial dimulai
		if ui_anim:
			ui_anim.play("tulisan_berkedip")
			# SET BAHASA TOMBOL SKIP DI SINI
		if btn_skip:
			if Global.bahasa_aktif == "id":
				btn_skip.text = "LEWATI TUTORIAL"
			else:
				btn_skip.text = "SKIP TUTORIAL"
		
		indeks_kalimat = 0
		tampilkan_kalimat_berurut()

func tampilkan_kalimat_berurut():
	if Global.sudah_baca_tutorial:
		return
	var label = get_tree().current_scene.find_child("TutorialLabel", true)
	var box = get_tree().current_scene.find_child("TutorialBox", true)
	
	if label and box.visible: # Cek apakah box masih tampak
		label.text = ""
		var bahasa = Global.bahasa_aktif
		var teks_tujuan = tutorial_data[bahasa][indeks_kalimat]
		
		# AKTIFKAN STATUS MENGETIK
		tutorial_sedang_mengetik = true
		
		for huruf in teks_tujuan:
			# REM DARURAT: Jika box ditutup atau skip ditekan, hancurkan loop ini sekarang juga!
			if not box.visible or not tutorial_sedang_mengetik:
				return
			
			label.text += huruf
			await get_tree().create_timer(0.08, false).timeout
			
		tutorial_sedang_mengetik = false
		
		# Jeda baca (Bisa di-skip juga)
		await get_tree().create_timer(3.0, false).timeout
		if not box.visible: return
		
		indeks_kalimat += 1
		if indeks_kalimat < tutorial_data[bahasa].size():
			tampilkan_kalimat_berurut()
		else:
			selesai_tutorial()

func selesai_tutorial():
	tutorial_sedang_mengetik = false # Matikan mesin ketik
	var box = get_tree().current_scene.find_child("TutorialBox", true)
	var ui_anim = get_tree().current_scene.find_child("AnimationPlayer", true)
	
	if box: box.hide()
	
	# Hentikan animasi berkedip saat tutorial selesai
	if ui_anim:
		ui_anim.stop()
		
	can_move = true
	Global.sudah_baca_tutorial = true
	Global.save_data() # Simpan supaya besok tidak muncul lagi

func _on_btn_skip_pressed() -> void:
	var bahasa = Global.bahasa_aktif
	# Kita set indeks ke jumlah maksimal kalimat supaya loop berhentinya pas
	indeks_kalimat = tutorial_data[bahasa].size()
	
	# Langsung panggil fungsi selesai
	selesai_tutorial()
# ==============================
# JEBAKAN LUBANG (Tetap Menggunakan Unique Name %)
# ==============================

func _on_lubang_jebakan_body_entered(body: Node2D) -> void:
	if body == self:
		var anim = %AnimasiLubang
		
		# CEK APAKAH POSISI DI KIRI (x < 500)
		if body.global_position.x < 500:
			# Matikan collision agar jatuh
			%CollisionLubang.set_deferred("disabled", true)
			
			# Jalankan animasi hanya jika lubang kiri belum pernah jebol
			if not lubang_kiri_jebol:
				anim.play("jebol_kiri")
				lubang_kiri_jebol = true
				
		# JIKA POSISI DI KANAN
		else:
			# Matikan collision agar jatuh
			%CollisionLubang2.set_deferred("disabled", true)
			
			# Jalankan animasi hanya jika lubang kanan belum pernah jebol
			if not lubang_kanan_jebol:
				anim.play("jebol_kanan")
				lubang_kanan_jebol = true
# ==============================
# MATI & RESPAWN
# ==============================

func _on_area_mati_body_entered(body):
	if body == self:
		death_effect()

func death_effect(_body = null):
	if transitioning: return
	$SfxWalk.stop() # Paksa suara jalan berhenti saat mati
	$SfxDeath.play()
	can_move = false
	velocity = Vector2.ZERO
	
	# --- TAMBAHAN: MENGHENTIKAN SLIME ---
	# Kita cari semua slime yang ada di group "slime"
	var all_slimes = get_tree().get_nodes_in_group("slime")
	for slime in all_slimes:
		# Opsi A: Matikan seluruh script slime agar diam total
		slime.set_physics_process(false)
		
		# Opsi B: Jika slime punya animasi, kamu bisa paksa ke "idle"
		if slime.has_node("AnimatedSprite2D"):
			slime.get_node("AnimatedSprite2D").stop()
	# ------------------------------------

	var ui_anim = get_tree().current_scene.find_child("AnimationPlayer")
	if ui_anim:
		ui_anim.play("fade_out")
		await ui_anim.animation_finished
	
	get_tree().reload_current_scene()

# ==============================
# TRANSISI MAP OTOMATIS (Level 1 -> 2 -> 3 -> dst)
# ==============================

func _on_area_next_map_body_entered(body: Node2D) -> void:
	if body == self and not transitioning:
		# 1. Start transisi
		start_transition()
		
		# 2. CARA PINTAR:
		# Kita ambil node yang mengirim sinyal ini menggunakan 'get_incoming_connections()'
		# ATAU lebih simpel lagi, kita ambil langsung dari siapa yang memanggil:
		var area_yang_disentuh = get_world_2d().direct_space_state
		
		# TAPI, cara yang paling pas untuk kasus kamu adalah:
		# Karena fungsi ini dipanggil oleh Area2D, kita bisa pakai 'self' 
		# jika kita tahu areanya. Karena kita tidak tahu, gunakan ini:
		
		# Cek area mana yang sedang bersentuhan dengan Player
		var area_list = get_tree().get_nodes_in_group("area_next_map")
		for area in area_list:
			if area.overlaps_body(self):
				area.set_deferred("monitoring", false) # Matikan area itu saja!
	
# Update fungsi transisi kamu
func start_transition():
	if transitioning: return
	transitioning = true
	can_move = false
	
	var cam = get_viewport().get_camera_2d()
	if not cam: return

	var target_x = 0.0
	
	# Logika Transisi Baru (Mulai dari yang tertinggi)
	if cam.position.x >= (MAP_WIDTH * 7) - 100: # LEVEL 8 -> 9
		target_x = MAP_WIDTH * 8
		if has_node("%CheckpointLevel9"):
			Global.posisi_spawn_terakhir = get_node("%CheckpointLevel9").global_position
			Global.posisi_spawn_terakhir.y -= 50
	
	elif cam.position.x >= (MAP_WIDTH * 6) - 100: # LEVEL 7 -> 8
		target_x = MAP_WIDTH * 7
		if has_node("%CheckpointLevel8"):
			Global.posisi_spawn_terakhir = get_node("%CheckpointLevel8").global_position
			Global.posisi_spawn_terakhir.y -= 50
	
	elif cam.position.x >= (MAP_WIDTH * 5) - 100: # LEVEL 6 -> 7
		target_x = MAP_WIDTH * 6
		if has_node("%CheckpointLevel7"):
			Global.posisi_spawn_terakhir = get_node("%CheckpointLevel7").global_position
			Global.posisi_spawn_terakhir.y -= 50
	
	elif cam.position.x >= (MAP_WIDTH * 4) - 100: # LEVEL 5 -> 6
		target_x = MAP_WIDTH * 5
		if has_node("%CheckpointLevel6"):
			Global.posisi_spawn_terakhir = get_node("%CheckpointLevel6").global_position
			Global.posisi_spawn_terakhir.y -= 50
	
	elif cam.position.x >= (MAP_WIDTH * 3) - 100: # KAMERA DI LEVEL 4 -> PINDAH KE LEVEL 5
		target_x = MAP_WIDTH * 4
		if has_node("%CheckpointLevel5"):
			Global.posisi_spawn_terakhir = get_node("%CheckpointLevel5").global_position
			Global.posisi_spawn_terakhir.y -= 50
			
	elif cam.position.x >= (MAP_WIDTH * 2) - 100: # KAMERA DI LEVEL 3 -> PINDAH KE LEVEL 4
		target_x = MAP_WIDTH * 3
		if has_node("%CheckpointLevel4"):
			Global.posisi_spawn_terakhir = get_node("%CheckpointLevel4").global_position
			Global.posisi_spawn_terakhir.y -= 50
			
	elif cam.position.x >= MAP_WIDTH - 100: # KAMERA DI LEVEL 2 -> PINDAH KE LEVEL 3
		target_x = MAP_WIDTH * 2
		if has_node("%CheckpointLevel3"):
			Global.posisi_spawn_terakhir = get_node("%CheckpointLevel3").global_position
			Global.posisi_spawn_terakhir.y -= 50
			
	else: # KAMERA DI LEVEL 1 -> PINDAH KE LEVEL 2
		target_x = MAP_WIDTH
		if has_node("%CheckpointLevel2"):
			Global.posisi_spawn_terakhir = get_node("%CheckpointLevel2").global_position
			Global.posisi_spawn_terakhir.y -= 50

	# Jalankan transisi geser kamera miring (Tween)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(cam, "position:x", target_x, 1.2)
	
	Global.level_saat_ini += 1
	Global.save_data()
	
	update_label_level_ingame()
	
	await tween.finished
	can_move = true
	transitioning = false

# Di script checkpoint.gd
func _on_checkpoint_level_2_body_entered(body: Node2D) -> void:
	if body.name == "Player" and Global.level_saat_ini <= 2:
		var safe_pos = global_position
		safe_pos.y -= 50 # Biar nggak nembus lantai
		Global.posisi_spawn_terakhir = safe_pos
		Global.level_saat_ini = 2 # Set ke level 2
		Global.save_data() # <--- PANGGIL FUNGSI SAVE

func _on_checkpoint_level_3_body_entered(body: Node2D) -> void:
	if body.name == "Player" and Global.level_saat_ini <= 3:
		var safe_pos = global_position
		safe_pos.y -= 50 # Agar player tidak spawn di dalam tanah
		
		Global.posisi_spawn_terakhir = safe_pos
		Global.level_saat_ini = 3
		Global.save_data() # Simpan permanen ke user://save_game.dat

func _on_checkpoint_level_1_body_entered(body: Node2D) -> void:
	if body.name == "Player" and Global.level_saat_ini == 1:
		var safe_pos = global_position
		safe_pos.y -= 50
		
		Global.posisi_spawn_terakhir = safe_pos
		Global.level_saat_ini = 1
		Global.save_data()

func _on_jebakan_duri_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	
	print("Kena duri statis!")
	death_effect()

func _on_lubang_jebakan_2_body_entered(body: Node2D) -> void:
	if body == self:
		sedang_di_dalam_area_jebakan = true

func _on_lubang_jebakan_2_body_exited(body: Node2D) -> void:
	if body == self:
		sedang_di_dalam_area_jebakan = false
		
func proses_logika_jebakan_aktif():
	if not sedang_di_dalam_area_jebakan: return
	
	var current_x = global_position.x
	var anim = $"../../Hazards/LubangJebakan2/VisualLubang"

	# 1. LOGIKA JEBAKAN BERGESER (Area Kiri: misal X antara 1800 - 2050)
	if current_x > 1800 and current_x < 2050:
		if not jebakan_sudah_aktif:
			jebakan_sudah_aktif = true
			print("Logika Geser Terdeteksi di X: ", current_x)
			
			%TanahKiri.set_deferred("disabled", false)
			%TanahKanan.set_deferred("disabled", true)
			if anim: anim.play("geser_jebakan")

	# 2. LOGIKA LANTAI JEBOL (Area Kanan: misal X di atas 2150)
	elif current_x >= 2080:
		if not jebakan_biasa_aktif:
			jebakan_biasa_aktif = true
			
			if anim: anim.play("muncul_lubang2")
			
			# Delay sebentar biar ga langsung jatoh banget
			%TanahJebakan2.set_deferred("disabled", true)

func _on_jebakan_duri_2_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	var anim_duri = %AnimDuri
	if anim_duri:
		anim_duri.play("idle")
	await get_tree().create_timer(0.05).timeout
	death_effect()

func _on_jebakan_duri_3_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	var anim_duri2 = %AnimDuri2
	if anim_duri2:
		anim_duri2.play("idle")
	await get_tree().create_timer(0.05).timeout
	death_effect()

func _on_jebakan_duri_4_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	var anim_duri2 = %AnimDuri3
	if anim_duri2:
		anim_duri2.play("idle")
	await get_tree().create_timer(0.05).timeout
	death_effect()

func _on_checkpoint_level_4_body_entered(body: Node2D) -> void:
	if body.name == "Player" and Global.level_saat_ini <= 4:
		var safe_pos = global_position
		safe_pos.y -= 50
		
		Global.posisi_spawn_terakhir = safe_pos
		Global.level_saat_ini = 4
		Global.save_data()
		print("Progress Level 4 BERHASIL DISIMPAN!")

func _on_jebakan_duri_5_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	var anim_duri2 = %AnimDuri4
	if anim_duri2:
		anim_duri2.play("idle")
	await get_tree().create_timer(0.05).timeout
	death_effect()
	
func update_label_level_ingame():
	# Script ini mencari node bernama "LevelLabel"
	var label = get_tree().current_scene.find_child("LevelLabel", true)
	
	if label:
		# Cek bahasa dulu
		var teks_awal = "Level: "
		if Global.bahasa_aktif == "en":
			teks_awal = "Stage: "
			
		# Gabungkan teks dengan angka level dari Global
		label.text = teks_awal + str(Global.level_saat_ini)

func _on_mekanik_level_4_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		print("SENSOR AKURAT: Player berhasil dideteksi!")
		
		# Menggunakan get_node_or_null dengan jalur absolut dari root scene
		# Gantilah 'Chapter_1' dengan nama Root Node paling atas di scene kamu
		var manager_animasi = get_node_or_null("/root/Chapter1/Hazards/MekanikLevel4/FisikaManager")
		
		if manager_animasi:
			manager_animasi.play("jalankan_jebakan")
		else:
			print("ERROR: Jalur AnimationPlayer salah, tidak ditemukan!")

func _on_checkpoint_level_5_body_entered(body: Node2D) -> void:
	if body.name == "Player" and Global.level_saat_ini <= 5:
		var safe_pos = global_position
		safe_pos.y -= 50
		
		Global.posisi_spawn_terakhir = safe_pos
		Global.level_saat_ini = 5
		Global.save_data()
		print("Progress Level 5 BERHASIL DISIMPAN!")

func _on_checkpoint_level_6_body_entered(body: Node2D) -> void:
	if body.name == "Player" and Global.level_saat_ini <= 6:
		var safe_pos = global_position
		safe_pos.y -= 50 # Agar player tidak spawn tertanam di dalam tanah
		
		Global.posisi_spawn_terakhir = safe_pos
		Global.level_saat_ini = 6
		Global.save_data() # Simpan data ke save_game.dat
		print("Progress Level 6 BERHASIL DISIMPAN!")

func _on_pintu_finish_body_entered(body: Node2D) -> void:
	if body == self:
		# 1. Hapus data save (RESET TOTAL)
		if FileAccess.file_exists("user://savegame.save"):
			DirAccess.remove_absolute("user://savegame.save")
		
		# 2. Reset Variabel Global (Opsional, buat jaga-jaga)
		Global.level_saat_ini = 1
		
		# 3. PINDAH SCENE (Ini akan memuat ulang Lobby dari kondisi awal)
		get_tree().change_scene_to_file("res://Lobby.tscn")

func _on_checkpoint_level_7_body_entered(body: Node2D) -> void:
	if body.name == "Player" and Global.level_saat_ini <= 7:
		var safe_pos = global_position
		safe_pos.y -= 50
		Global.posisi_spawn_terakhir = safe_pos
		Global.level_saat_ini = 7
		Global.save_data()
		print("Progress Level 7 BERHASIL DISIMPAN!")

func _on_checkpoint_level_8_body_entered(body: Node2D) -> void:
	if body.name == "Player" and Global.level_saat_ini <= 8:
		var safe_pos = global_position
		safe_pos.y -= 50
		Global.posisi_spawn_terakhir = safe_pos
		Global.level_saat_ini = 8
		Global.save_data()
		print("Progress Level 8 BERHASIL DISIMPAN!")
		
func _on_checkpoint_level_9_body_entered(body: Node2D) -> void:
	if body.name == "Player" and Global.level_saat_ini <= 9:
		var safe_pos = global_position
		safe_pos.y -= 50
		Global.posisi_spawn_terakhir = safe_pos
		Global.level_saat_ini = 9
		Global.save_data()
		print("Progress Level 9 BERHASIL DISIMPAN!")

func _on_jebakan_duri_6_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	var anim_duri2 = %AnimDuri5
	if anim_duri2:
		anim_duri2.play("idle")
	await get_tree().create_timer(0.05).timeout
	death_effect()

func _on_jebakan_duri_7_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	var anim_duri2 = %AnimDuri6
	if anim_duri2:
		anim_duri2.play("idle")
	await get_tree().create_timer(0.05).timeout
	death_effect()

func _on_jebakan_duri_8_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	var anim_duri2 = %AnimDuri7
	if anim_duri2:
		anim_duri2.play("idle")
	await get_tree().create_timer(0.05).timeout
	death_effect()

func _on_jebakan_duri_9_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	var anim_duri2 = %AnimDuri8
	if anim_duri2:
		anim_duri2.play("idle")
	await get_tree().create_timer(0.05).timeout
	death_effect()

func setup_jebakan():
	var sensor = get_tree().current_scene.get_node_or_null("Hazards/RantingJatuh/SensorJatuh")
	var benda = get_tree().current_scene.get_node_or_null("Hazards/RantingJatuh/BendaJatuh")
	
	if sensor and benda:
		# Gunakan CONNECT_ONE_SHOT agar sinyal otomatis mati setelah terpicu
		if not sensor.body_entered.is_connected(_on_sensor_trigger):
			sensor.body_entered.connect(_on_sensor_trigger)
			
		if not benda.body_entered.is_connected(_on_jebakan_fatal):
			benda.body_entered.connect(_on_jebakan_fatal)

func _on_sensor_trigger(body):
	if body == self:
		var ranting_node = get_tree().current_scene.get_node_or_null("Hazards/RantingJatuh")
		if not ranting_node: return
		
		# 1. Jalankan animasi visual
		ranting_node.get_node("BendaJatuh/AnimatedSprite2D").play("jatuh")
		
		# 2. Matikan sensor permanen
		ranting_node.get_node("SensorJatuh/CollisionShape2D").set_deferred("disabled", true)
		
		# 3. Tunggu 0.5 detik (Waktu ranting turun sebelum bisa membunuh)
		await get_tree().create_timer(0.5).timeout
		
		# 4. Aktifkan collision fatal
		ranting_node.get_node("BendaJatuh/CollisionShape2D").set_deferred("disabled", false)
		
		# 5. Tunggu 0.5 detik lagi (Waktu collision aktif saat ranting menyentuh lantai)
		# Kamu bisa sesuaikan durasi ini, misalnya 0.3 atau 0.4 detik
		await get_tree().create_timer(0.4).timeout
		
		# 6. Matikan collision permanen (Aman dilewati)
		ranting_node.get_node("BendaJatuh/CollisionShape2D").set_deferred("disabled", true)
		
		print("Jebakan sudah tidak aktif, aman dilewati!")

func _on_jebakan_fatal(body):
	if body == self:
		print("Player kena jebakan!")
		death_effect()

func _on_jebakan_duri_10_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	var anim_duri2 = %AnimDuri9
	if anim_duri2:
		anim_duri2.play("idle")
	await get_tree().create_timer(0.05).timeout
	death_effect()
