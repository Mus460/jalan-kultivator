// Ambang Bayer 4x4 (0..1) pada koordinat piksel dunia.
float bayer4(vec2 p) {
	ivec2 i = ivec2(p) & ivec2(3);
	int x = i.x ^ i.y;
	int v = ((x & 1) << 3) | ((i.y & 1) << 2) | (x & 2) | ((i.y & 2) >> 1);
	return (float(v) + 0.5) / 16.0;
}
// Kuantisasi n pita; dithering hanya di sekitar batas pita supaya bidang luas tetap bersih.
float pita(float x, float n, float b) {
	x *= n;
	return (floor(x) + step(b, smoothstep(0.25, 0.75, fract(x)))) / n;
}
