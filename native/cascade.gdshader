shader_type spatial;
render_mode cull_disabled,blend_mix;
void fragment(){
	float r=sin(UV.x*72.0+sin(UV.y*16.0-TIME*2.0))*0.5+0.5;
	float flow=sin(UV.y*52.0-TIME*17.0+UV.x*30.0)*.5+.5;
	ALBEDO=mix(vec3(.28,.52,.6),vec3(.91,.96,.98),r*.55+flow*.35);
	ROUGHNESS=.28;
	ALPHA=.88*smoothstep(0.0,.12,UV.x)*smoothstep(1.0,.88,UV.x);
}
