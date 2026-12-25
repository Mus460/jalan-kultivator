// Gaya 3D. Satu petak = 1 m. Tanah yang lebih tinggi digeser searah pandangan (GESER), jadi titik (x, z) dunia
// selalu jatuh di titik layar yang sama dengan gaya 2,5D, setinggi apa pun tanahnya.
const float GESER = 1.224745;
global uniform vec4 tiga_cuaca;   // basah, salju, malam 0..1, waktu
float hash1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
uniform sampler2D derau : repeat_enable, filter_linear;      // 256x256 titik acak: satu bacaan menggantikan empat hash
float ns(vec2 p) { vec2 i = floor(p), f = p - i; return textureLod(derau, (i + f * f * (3.0 - 2.0 * f) + 0.5) / 256.0, 0.0).r; }
