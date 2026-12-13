shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
uniform float strength=.42;
void fragment(){
	float radius=length((UV-.5)*2.0);
	ALBEDO=vec3(.025,.020,.015);
	ALPHA=(1.0-smoothstep(.16,1.0,radius))*strength;
}
