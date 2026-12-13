shader_type spatial;
render_mode diffuse_burley;
uniform vec4 base_color : source_color = vec4(1.0);
uniform sampler2D ground_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_texture : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile_size = 2.6;
uniform float grain = 0.16;
uniform bool use_normal = false;
uniform float snow = 0.0;
varying vec3 world;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 p) {
	vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	float broad=noise(world.xz*0.12)*0.6+noise(world.xz*0.7)*0.4;
	vec2 uv=world.xz/tile_size;
	vec3 fine=texture(ground_texture,uv).rgb;
	vec3 coarse=texture(ground_texture,uv*0.23+vec2(0.37,0.52)).rgb;
	ALBEDO=mix(base_color.rgb*mix(fine,coarse,0.24)*(0.85+broad*0.30),vec3(0.84,0.91,0.97)*(0.84+broad*0.18),snow);
	ROUGHNESS=0.90;
	if(use_normal){
		NORMAL_MAP=texture(normal_texture,uv).rgb;
		NORMAL_MAP_DEPTH=0.65;
	}
}
