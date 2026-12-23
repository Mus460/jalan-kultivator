extends RefCounted
## Menyelinap di sekitar pohon, batu, dan sudut: World.move hanya bergeser pada dinding lurus dan macet di benda bulat.

## Langkah menyamping bila arah tujuan tertutup tetapi ada celah di dekatnya; ZERO bila memang buntu.
static func slip(p: Vector2, delta: Vector2, half: float) -> Vector2:
	# Diperiksa per sumbu, yang dominan dulu: celah antarpohon hanya selebar beberapa piksel dan selalu tegak lurus sumbu.
	var axes: Array[Vector2] = [Vector2(signf(delta.x), 0), Vector2(0, signf(delta.y))]
	if absf(delta.y) > absf(delta.x): axes.reverse()
	for dir in axes:
		if dir == Vector2.ZERO or not _shut(p, dir, half): continue
		var n := dir.orthogonal()
		if n.dot(delta) < 0.0: n = -n
		for back: float in [0.0, 1.5]:      # sisi batang melengkung: kadang harus mundur sedikit
			for k in range(1, 11):
				for side: float in [1.0, -1.0]:
					var q := p + n * side * k - dir * back
					if World._box(q, half, false) or World._box(p + (q - p) * 0.5, half, false) or _shut(q + dir * back, dir, half): continue
					var m := n * side * minf(k, delta.length() * 0.8)
					return m - dir * m.length() if World._box(p + m, half, false) else m
	return Vector2.ZERO

## Hanya sudut kotak yang diperiksa World._box, jadi satu titik di depan bisa meleset melangkahi batang.
static func _shut(p: Vector2, dir: Vector2, half: float) -> bool:
	return World._box(p + dir, half, false) or World._box(p + dir * 2.5, half, false) or World._box(p + dir * 4.0, half, false)
