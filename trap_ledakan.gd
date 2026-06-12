extends Area2D

@onready var anim = $AnimatedSprite2D
@onready var hitbox_sakit = $AreaMati/CollisionShape2D

var sudah_aktif = false

func _ready():
	# 1. Pastikan kolisi sakit mati total di awal game
	if hitbox_sakit:
		hitbox_sakit.set_deferred("disabled", true)
	
	anim.stop()
	anim.frame = 0

func _on_body_entered(body):
	# PLAYER MASUK SENSOR LUAR
	if body.name == "Player" and not sudah_aktif:
		sudah_aktif = true
		# Putar animasi bakar (peringatan ranjau aktif)
		anim.play("bakar")
		
		# TUNGGU sampai animasi bakar benar-benar selesai seluruh framenya!
		await anim.animation_finished
		
		# Setelah animasi bakar selesai, baru panggil fungsi meledak
		pemicu_ledakan_utama()

func pemicu_ledakan_utama():
	anim.play("meledak")
	
	# Nyalakan kolisi lingkaran sakit agar Player bisa mati
	if hitbox_sakit:
		hitbox_sakit.set_deferred("disabled", false)
	
	# Biarkan kolisi AKTIF selama 0.4 detik (waktu yang pas saat visual ledakan membesar)
	await get_tree().create_timer(0.4).timeout
	
	# Setelah 0.4 detik, matikan kolisinya agar area kembali aman diinjak
	if hitbox_sakit:
		hitbox_sakit.set_deferred("disabled", true)
	
	# Tunggu sisa sisa asap animasi meledak sampai benar-benar hilang
	await anim.animation_finished

func _on_area_mati_body_entered(body):
	# JIKA PLAYER TERKENA KOLISI LINGKARAN SAKIT
	if body.name == "Player":
		
		# Panggil fungsi mati di script Player kamu
		if body.has_method("death_effect"):
			body.death_effect()
		elif body.has_method("call_death_effect"):
			body.call_death_effect()
