shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D coat_tex:source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D coat_normal:hint_normal,filter_linear_mipmap_anisotropic;
uniform vec4 dye:source_color=vec4(0.7,0.35,0.13,1.0);
uniform float light_mane=0.0;
uniform float effort=0.0;
uniform float breath=0.0;
uniform float variant_tint=0.0;
uniform float stride_phase=0.0;
varying float local_y;
void vertex(){
	local_y=VERTEX.y;
	// Subtle stride-driven surface flex, not a muscle simulation.
	float body=smoothstep(.48,.76,local_y)*(1.0-smoothstep(1.1,1.36,local_y));
	VERTEX+=NORMAL*body*(effort*.0025*sin(stride_phase*6.283+VERTEX.z*5.0)+breath*.0015);
}
void fragment(){
	vec3 src=texture(coat_tex,UV).rgb;
	float lum=dot(src,vec3(.299,.587,.114));
	float coat=smoothstep(.025,.13,src.r-src.b)*smoothstep(.04,.16,lum);
	vec3 toned=dye.rgb*clamp(.42+lum*1.8,.35,1.35);
	vec3 result=mix(src,toned,coat*.92);
	float hair=(1.0-smoothstep(.075,.20,lum))*smoothstep(.65,1.12,local_y);
	result=mix(result,vec3(.77,.67,.47)*(.55+lum*2.0),hair*light_mane*.72);
	ALBEDO=clamp(result,0.0,1.0);
	ALBEDO=mix(ALBEDO,ALBEDO*mix(vec3(.8),dye.rgb*1.6,.65),variant_tint*.75);
	ROUGHNESS=mix(.76,.48,effort*coat);
	ALBEDO*=mix(1.0,.90,effort*coat);
	SPECULAR=mix(.35,.55,effort*coat);
	METALLIC=0.0;
	NORMAL_MAP=texture(coat_normal,UV).rgb;
	NORMAL_MAP_DEPTH=.60;
}
