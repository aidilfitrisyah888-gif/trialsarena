extends Node

var skin_aktif = "Rabbot"
var sudah_baca_tutorial = false
var bahasa_aktif = "id"
var posisi_spawn_terakhir = Vector2.ZERO
var level_saat_ini = 1
# Tambahkan variabel volume agar bisa disimpan juga
var vol_music = 100.0
var vol_sfx = 100.0

const SAVE_PATH = "user://save_game.dat"

func _ready():
	load_data()

func save_data():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var data = {
			"level": level_saat_ini,
			"pos_x": posisi_spawn_terakhir.x,
			"pos_y": posisi_spawn_terakhir.y,
			"tutorial": sudah_baca_tutorial,
			"bahasa": bahasa_aktif,
			"skin": skin_aktif,
			"vol_music": vol_music, # Simpan volume musik
			"vol_sfx": vol_sfx      # Simpan volume SFX
		}
		file.store_var(data)
		file.close()

func load_data():
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var data = file.get_var()
			file.close()
			
			# Ambil data dengan nilai default jika kunci tidak ditemukan
			level_saat_ini = data.get("level", 1)
			posisi_spawn_terakhir = Vector2(data.get("pos_x", 0), data.get("pos_y", 0))
			sudah_baca_tutorial = data.get("tutorial", false)
			bahasa_aktif = data.get("bahasa", "id")
			skin_aktif = data.get("skin", "Rabbot")
			vol_music = data.get("vol_music", 50.0)
			vol_sfx = data.get("vol_sfx", 50.0)
			
			# Langsung terapkan bahasa setelah load
			# TranslationServer.set_locale(bahasa_aktif) # Jika pakai sistem lokalisasi Godot

# Tambahkan fungsi ini agar bisa dipanggil dari mana saja
func update_bahasa(kode_bahasa):
	bahasa_aktif = kode_bahasa
	save_data() # LANGSUNG SIMPAN setiap kali ganti bahasa
