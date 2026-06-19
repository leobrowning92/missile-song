# ABOUTME: Shared terrain height field — wraps FastNoiseLite so the mesh and the
# ABOUTME: target spawner sample the exact same surface. No scene-tree dependencies.
class_name TerrainHeight
extends RefCounted

var _noise: FastNoiseLite
var _amplitude: float

func _init(noise_seed: int, frequency: float, amplitude: float) -> void:
	_amplitude = amplitude
	_noise = FastNoiseLite.new()
	_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise.seed = noise_seed
	_noise.frequency = frequency

# Surface height at world (x, z). FastNoiseLite returns ~[-1, 1]; clamp so the
# result is strictly bounded by amplitude.
func height_at(x: float, z: float) -> float:
	return clampf(_noise.get_noise_2d(x, z), -1.0, 1.0) * _amplitude
