shader_type sky;
#include "res://shaders/ciel.gdshaderinc"
void sky() { COLOR = AT_CUBEMAP_PASS ? mix(bas, milieu, smoothstep(-0.2, 0.7, EYEDIR.y)) : ciel(EYEDIR); }
