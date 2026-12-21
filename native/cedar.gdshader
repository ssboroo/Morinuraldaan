shader_type spatial;
uniform vec4 stain:source_color;
varying vec3 local;
varying vec3 pos;
void vertex(){
	local=VERTEX;
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){
	vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void fragment(){
	vec2 p=vec2(local.z+local.x,local.y+local.x);
	float knots=noise(p*vec2(3.,18.)+floor(pos.z*.14));
	float grain=noise(p*vec2(5.,205.)+knots*4.);
	float cut=sin(245.*p.y+knots*17.);
	float fading=noise(pos.xz*3.+pos.y*8.);
	ALBEDO=mix(stain.rgb,vec3(.29,.17,.084),smoothstep(.68,.87,fading)*.24)*(.70+grain*.27+knots*.15+cut*.035);
	ROUGHNESS=.76+grain*.16;
}