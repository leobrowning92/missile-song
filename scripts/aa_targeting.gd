# ABOUTME: Pure targeting math for AA guns — no scene tree dependencies.
# ABOUTME: Picks the index of the nearest point to an origin so guns can lock the closest missile.
class_name AaTargeting
extends RefCounted

# Returns the index of the point closest to `from`, or -1 if `points` is empty.
static func nearest_index(from: Vector3, points: Array) -> int:
	var best := -1
	var best_dist := INF
	for i in points.size():
		var d: float = from.distance_squared_to(points[i])
		if d < best_dist:
			best_dist = d
			best = i
	return best
