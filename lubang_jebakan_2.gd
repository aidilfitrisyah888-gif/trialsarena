extends Area2D

@onready var fisika_lantai = %FisikaLantaiGeser
@onready var sprite_visual = $VisualLubang

var sudah_geser : bool = false

func _ready() -> void:
	if fisika_lantai:
		fisika_lantai.disabled = false # Di awal game lantai padat aman diinjak
	else:
		print("ERROR: Node %FisikaLantaiGeser tidak ditemukan! Cek apakah sudah nyalakan Unique Name.")

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and not sudah_geser:
		sudah_geser = true
		
		# Memutar animasi khusus lantai geser Level 5
		sprite_visual.play("lantai_geser")
		
		# Hilangkan fisikanya agar lantai berlubang secara mekanik
		if fisika_lantai:
			fisika_lantai.set_deferred("disabled", true)
