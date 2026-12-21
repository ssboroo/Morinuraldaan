shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D coat_tex:source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D coat_normal:hint_normal,filter_linear_mipmap_anisotropic;
uniform sampler2D coat_orm:filter_linear_mipmap_anisotropic;
uniform vec4 rider_color:source_color=vec4(0.10,0.32,0.62,1.0);
void fragment(){
	vec3 original=texture(coat_tex,UV).rgb;
	float cloth=smoothstep(0.025,0.11,original.b-original.r)*smoothstep(-0.02,0.04,original.b-original.g);
	float value=max(dot(original,vec3(.2126,.7152,.0722)),0.035);
	vec3 dyed=rider_color.rgb*(0.30+value*1.9);
	float weave=sin(UV.x*2200.)*sin(UV.y*2100.)*clamp(1.-length(fwidth(UV))*950.,0.,1.);
	ALBEDO=mix(original,dyed*(1.+weave*.08),cloth*.78);
	RIM=cloth*.18;
	RIM_TINT=.65;
	vec3 orm=texture(coat_orm,UV).rgb;
	AO=orm.r;
	ROUGHNESS=clamp(mix(orm.g,0.56,cloth*0.55),0.30,0.90);
	METALLIC=0.0;
	NORMAL_MAP=texture(coat_normal,UV).rgb;
	NORMAL_MAP_DEPTH=0.9;
}
