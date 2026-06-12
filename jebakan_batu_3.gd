extends Area2D

var sudah_pancing = false
@onready var anim = $AnimBatu
@onready var hitbox_mati = $AreaMatiBatu/CollisionMati
@onready var camera = get_viewport().get_camera_2d()

func _ready():
	anim.frame = 0 # Mulai dari gambar map normal (batu di atas)
	hitbox_mati.disabled = true # Matikan dulu mautnya

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and not sudah_pancing:
		sudah_pancing = true
		jalankan_jebakan()

func jalankan_jebakan():
	# Kita ganti frame manual satu-satu biar bisa kita kontrol mautnya
	# Frame 1: Batu mulai turun sedikit
	anim.frame = 0
	await get_tree().create_timer(0.1).timeout
	
	# Frame 2: Batu makin turun, nyalakan hitbox
	anim.frame = 1
	hitbox_mati.disabled = false
	hitbox_mati.position.y = 116 # Sesuaikan angka Y ini agar pas dengan gambar batu di frame 2
	await get_tree().create_timer(0.2).timeout
	
	# Frame 3: Batu di tengah
	anim.frame = 2
	hitbox_mati.position.y = 272 # Sesuaikan lagi
	await get_tree().create_timer(0.1).timeout
	
	# Frame 4: Batu menghantam lantai
	anim.frame = 3
	hitbox_mati.position.y = 389 # Sesuaikan sampai menyentuh lantai
	await get_tree().create_timer(0.2).timeout
	
	# Frame 5: Batu hilang/menembus bawah
	anim.frame = 4
	hitbox_mati.disabled = true # Player aman sekarang

# Signal dari AreaMatiBatu
func _on_area_mati_batu_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		
		# 1. AMBIL SPRITE PLAYER
		# Kita cari node Sprite di dalam Player secara otomatis
		var sprite = body.get_node_or_null("Sprite2D")
		if not sprite:
			sprite = body.get_node_or_null("AnimatedSprite2D")

		# 2. MULAI EFEK DRAMATIS
		Engine.time_scale = 0.05 # Slow motion biar kerasa hantamannya
		
		var tween = create_tween()
		
		# --- EFEK GETAR LAYAR (SHAKE) ---
		if camera:
			tween.tween_property(camera, "offset", Vector2(20, 20), 0.03)
			tween.chain().tween_property(camera, "offset", Vector2(-20, -20), 0.03)
			tween.chain().tween_property(camera, "offset", Vector2(0, 0), 0.03)

		# --- EFEK "BLUR" PALSU PADA CHARACTER ---
		if sprite:
			# Kita buat sprite-nya agak transparan dan membesar sedikit (seperti bayangan blur)
			tween.parallel().tween_property(sprite, "modulate:a", 0.3, 0.05) # Jadi transparan
			tween.parallel().tween_property(sprite, "scale", sprite.scale * 1.2, 0.05) # Membesar
			
		# 3. TUNGGU BENTURAN SELESAI
		await get_tree().create_timer(0.2, true, false, true).timeout
		
		# 4. RESET SEMUA SEBELUM MATI
		Engine.time_scale = 1.0
		if sprite:
			sprite.modulate.a = 1.0
			sprite.scale /= 1.2 # Kembalikan ukuran asli
		
		# 5. PANGGIL FUNGSI MATI
		if body.has_method("death_effect"):
			body.death_effect()
