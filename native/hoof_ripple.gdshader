shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
uniform float age=2.0;
void fragment(){
	float r=length((UV-.5)*2.0);
	float wave=abs(r-age*.58);
	float ring=1.0-smoothstep(.018,.065,wave);
	float second=1.0-smoothstep(.012,.045,abs(r-age*.40));
	ALBEDO=vec3(.76,.88,.91);
	ALPHA=(ring*.6+second*.22)*max(0.0,1.0-age)*smoothstep(.01,.10,age);
}
