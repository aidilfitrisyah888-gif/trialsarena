extends Area2D

@onready var fisika_batu = %FisikaBatuMendarat
@onready var sprite_visual = $"../LubangJebakan2/VisualLubang"
@onready var area_damage = $"../AreaMatiBatu"

var sudah_jatuh : bool = false
var batu_meluncur : bool = false
var kecepatan_batu : float = 600.0 

# TENTUKAN BATAS BAWAH (Ganti angka 500.0 ini dengan koordinat Y lantai dasar Level 5 kamu)
var batas_lantai_bawah : float = 599.0 

func _ready() -> void:
	if fisika_batu:
		fisika_batu.set_deferred("disabled", true)

func _physics_process(delta: float) -> void:
	if batu_meluncur and is_instance_valid(area_damage):
		# Selama belum menyentuh batas lantai bawah, kotak sakit terus turun
		if area_damage.global_position.y < batas_lantai_bawah:
			area_damage.global_position.y += kecepatan_batu * delta
		else:
			# JIKA SUDAH MENYENTUH LANTAI, PROSES DIHENTIKAN DI SINI
			batu_meluncur = false
			
			# 1. Hancurkan kotak sakit
			area_damage.queue_free()
			
			# 2. Aktifkan jembatan padat di atas batu
			if fisika_batu:
				fisika_batu.set_deferred("disabled", false)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and not sudah_jatuh:
		sudah_jatuh = true
		
		if sprite_visual:
			sprite_visual.play("batu_jatuh")
			batu_meluncur = true # Aktifkan physics loop di atas
