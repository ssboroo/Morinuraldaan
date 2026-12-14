shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
uniform vec4 tint:source_color=vec4(.10,.075,.043,.52);
void fragment(){
	vec2 p=(UV-.5)*2.0;
	float shape=length(vec2(p.x*1.15,p.y));
	float outer=1.0-smoothstep(.80,.99,shape);
	float inner=smoothstep(.36,.60,shape);
	float heel=smoothstep(-.92,-.48,p.y);
	ALBEDO=tint.rgb;
	ALPHA=outer*inner*heel*tint.a;
}
