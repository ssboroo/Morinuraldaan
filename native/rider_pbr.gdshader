shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D coat_tex:source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D coat_normal:hint_normal,filter_linear_mipmap_anisotropic;
uniform sampler2D coat_orm:filter_linear_mipmap_anisotropic;
uniform vec4 rider_color:source_color=vec4(0.10,0.32,0.62,1.0);
void fragment(){
	vec3 original=texture(coat_tex,UV).rgb;
	float cloth=smoothstep(.008,.045,original.b-original.r)*smoothstep(.001,.034,original.b-original.g);
	float value=max(dot(original,vec3(.2126,.7152,.0722)),0.035);
	vec3 dyed=rider_color.rgb*(.17+value*2.9);
	float brocade=cos(UV.x*420.+sin(UV.y*290.))*cos(UV.y*420.-sin(UV.x*290.));
	dyed*=1.+brocade*.114*(1.-smoothstep(.001,.003,length(fwidth(UV))));
	float weave=sin(UV.x*2200.)*sin(UV.y*2100.)*clamp(1.-length(fwidth(UV))*950.,0.,1.);
	float skin=smoothstep(.08,.36,original.r)*smoothstep(.025,.14,original.r-original.b)*(1.-cloth);
	vec3 warm=original*mix(vec3(1.),vec3(.85,.72,.64),skin);
	ALBEDO=mix(warm,dyed*(1.+weave*.08)*.87,cloth*.87);
	SPECULAR=mix(.29,.18,skin);
	RIM=cloth*.12;
	RIM_TINT=.65;
	vec3 orm=texture(coat_orm,UV).rgb;
	AO=mix(.46,1.,orm.r);
	AO_LIGHT_AFFECT=.25;
	ROUGHNESS=clamp(mix(orm.g,0.56,cloth*0.55),0.30,0.90);
	METALLIC=0.0;
	NORMAL_MAP=texture(coat_normal,UV).rgb;
	NORMAL_MAP_DEPTH=0.9;
}
