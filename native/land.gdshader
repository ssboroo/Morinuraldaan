shader_type spatial;
render_mode diffuse_burley;
uniform vec4 base_color : source_color = vec4(1.0);
uniform sampler2D ground_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_texture : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile_size = 2.6;
uniform float grain = 0.16;
uniform bool use_normal = false;
uniform float snow = 0.0;
uniform bool road_mode=false;
uniform float wetness=0.0;
uniform sampler2D detail_texture:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D detail_normal:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform float detail_mix=0.0;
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
	vec3 surf=base_color.rgb*mix(fine,coarse,0.20)*(0.82+broad*0.36);
	if(road_mode){
		float d=-world.z;
		float center=9.0*sin(d*0.007)+4.0*sin(d*0.021)+1.8*sin(d*0.044);
		float across=world.x-center;
		float worn=noise(vec2(across*2.6,d*.19))*.5+.5*noise(vec2(across*5.,d*.7));
		float scatter=noise(world.xz*2.3);
		float bank=smoothstep(5.3,7.2,abs(across)+scatter*.7-.36);
		float grass=smoothstep(6.55,7.25,abs(across)+broad*.6+scatter*.37-.46);
		surf=mix(surf,texture(detail_texture,uv*1.7).rgb*base_color.rgb,.25*worn);
		float lane=abs(across-.38*sin(d*.081));
		float rut=(1.-smoothstep(.15,.89,abs(lane-2.4)))*(.6+.4*sin(d*.23));
		surf*=mix(.72,1.24,worn)*(1.-rut*(.21+.44*wetness));
		surf*=1.-.25*bank;
		surf=mix(surf,vec3(.14,.135,.036)*(.7+.6*scatter),grass*.82);
		surf=mix(surf,surf*vec3(.62,.71,.53),smoothstep(5.85,7.35,abs(across)+.42*broad));
	}
	if(!road_mode){
		float patch=noise(world.xz*.035)*.65+noise(world.xz*.19)*.35;
		float band=noise(world.xz*.064)+.15*noise(world.xz*.67);
		vec3 meadow=mix(vec3(.31,.41,.18),vec3(.86,.76,.37),smoothstep(.20,.88,patch));
		surf*=mix(meadow,vec3(.96,.95,.73),smoothstep(.41,.97,band));
		surf*=.80+.32*noise(world.xz*.023);
	}
	float mask=smoothstep(.15,.78,broad)*detail_mix;
	surf=mix(surf,texture(detail_texture,world.xz/2.2).rgb*base_color.rgb,mask);
	ALBEDO=mix(surf,vec3(0.84,0.91,0.97)*(0.84+broad*0.18),snow);
	ALBEDO*=mix(1.0,0.63,wetness);
	ROUGHNESS=mix(0.90,0.42,wetness);
	if(use_normal){
		NORMAL_MAP=mix(texture(normal_texture,uv).rgb,texture(detail_normal,world.xz/2.2).rgb,mask);
		NORMAL_MAP_DEPTH=mix(.78,.09,smoothstep(12.,75.,length(VERTEX)));
	}
}
