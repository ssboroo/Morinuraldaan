shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D meadow:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D meadow_normal:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D stone:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D stone_normal:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D soil:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D soil_normal:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform float rain_wetness=0.0;
uniform vec4 region_tint:source_color=vec4(1.0);
uniform float snow=0.0;
uniform float desert=0.0;
varying vec3 world;
varying float slope;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;slope=1.0-abs(NORMAL.y);}
void fragment(){
	vec2 uv=world.xz;
	float broad=noise(uv*.035)*.55+noise(uv*.15)*.45;
	float river_x=48.0*sin(world.z*.008)+20.0*sin(world.z*.019);
	float bank=1.0-smoothstep(8.0,24.0,abs(world.x-river_x));
	float trail=1.0-smoothstep(1.8,4.3,abs(world.z-28.0*sin(world.x*.007)));
	float rock=clamp(smoothstep(.08,.31,slope)*.8+smoothstep(.7,.96,broad)*.48,0.0,1.0);
	float dirt=max(bank,trail*.80);
	vec3 grass=texture(meadow,uv/2.7).rgb*mix(vec3(.27,.33,.12),vec3(.56,.59,.31),smoothstep(.16,.83,broad));
	vec3 land=mix(grass,texture(stone,uv/3.0).rgb,rock);
	ALBEDO=mix(land,texture(soil,uv/2.8).rgb,dirt);
	ALBEDO*=mix(.73,1.0,smoothstep(-.5,1.3,world.y));
	NORMAL_MAP=mix(mix(texture(meadow_normal,uv/2.7).rgb,texture(stone_normal,uv/3.0).rgb,rock),texture(soil_normal,uv/2.8).rgb,dirt);
	NORMAL_MAP_DEPTH=mix(.66,.06,smoothstep(10.,74.,length(VERTEX)));
	ALBEDO=mix(ALBEDO,texture(soil,uv/3.0).rgb*vec3(1.25,1.12,.82),desert*.9);
	ALBEDO=mix(ALBEDO,vec3(.84,.9,.94),snow*smoothstep(.2,.8,broad)*(1.0-bank));
	ALBEDO*=region_tint.rgb*mix(1.0,.70,rain_wetness);
	ROUGHNESS=mix(mix(.92,.57,bank),.47,rain_wetness);
}
