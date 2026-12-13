shader_type spatial;
render_mode diffuse_burley;
uniform vec4 base_color : source_color = vec4(0.46,0.55,0.29,1);
uniform float grain = 0.16;
varying vec3 world;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 p) {
	vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	float broad=noise(world.xz*0.12)*0.6+noise(world.xz*0.7)*0.4;
	float detail=noise(world.xz*15.0);
	ALBEDO=base_color.rgb*(0.82+broad*0.34+(detail-0.5)*grain);
	ROUGHNESS=0.92;
}
