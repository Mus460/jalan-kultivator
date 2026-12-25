extends SceneTree
## Hasil tools/tiga (model.py) -> game/art3d/*.res
## ./run.sh headless -s res://tests/panggang_tiga.gd [-- awalan]
const DARI := "res://../tools/tiga/hasil/"
const KE := "res://art3d/"

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var awal: String = a[0] if a else ""
	var dir := ProjectSettings.globalize_path(DARI)
	DirAccess.make_dir_absolute(KE)
	for n in DirAccess.get_files_at(dir):
		if n.ends_with(".m3") and n.begins_with(awal): _mesh(dir + n, n.get_basename())
	quit()

func _mesh(p: String, nama: String) -> void:
	var f := FileAccess.open(p, FileAccess.READ)
	assert(f.get_32() == 0x4d33)
	f.get_32()
	var m := ArrayMesh.new()
	for k in 2:
		var nv := f.get_32()
		var ni := f.get_32()
		var d := func(c: int) -> PackedFloat32Array: return f.get_buffer(nv * c * 4).to_float32_array() if nv else PackedFloat32Array()
		var pos: PackedFloat32Array = d.call(3); var nrm: PackedFloat32Array = d.call(3); var tg: PackedFloat32Array = d.call(4); var uv: PackedFloat32Array = d.call(2); var c: PackedFloat32Array = d.call(3); var x: PackedFloat32Array = d.call(2)
		var idx := f.get_buffer(ni * 4).to_int32_array() if ni else PackedInt32Array()
		if nv == 0: continue
		var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var U2 := PackedVector2Array(); var C := PackedColorArray()
		for i in nv:
			V.append(Vector3(pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2]))
			N.append(Vector3(nrm[i * 3], nrm[i * 3 + 1], nrm[i * 3 + 2]).normalized())
			U.append(Vector2(uv[i * 2], uv[i * 2 + 1])); U2.append(Vector2(x[i * 2], x[i * 2 + 1]))
			C.append(Color(clampf(c[i * 3], 0, 1), clampf(c[i * 3 + 1], 0, 1), clampf(c[i * 3 + 2], 0, 1)))
		var A := []
		A.resize(Mesh.ARRAY_MAX)
		A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TANGENT] = tg; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_TEX_UV2] = U2; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = idx
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
		m.surface_set_name(m.get_surface_count() - 1, ["padat", "daun"][k])
	ResourceSaver.save(m, KE + nama + ".res", ResourceSaver.FLAG_COMPRESS)
