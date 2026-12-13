shader_type spatial;
render_mode cull_disabled;
uniform vec4 cloth_color:source_color=vec4(0.05,0.28,0.64,1);
varying vec2 tex;
void vertex(){
	tex=UV;
	VERTEX.z+=sin(TIME*4.0+VERTEX.x*4.8+VERTEX.y)*0.12*(0.35+UV.x);
}
void fragment(){
	vec2 p=tex-vec2(0.5);
	float frame=step(abs(p.x),0.43)*step(abs(p.y),0.43)-step(abs(p.x),0.39)*step(abs(p.y),0.39);
	float diamond=1.0-step(0.23,abs(p.x)+abs(p.y));
	float center=1.0-step(0.08,length(p));
	ALBEDO=mix(cloth_color.rgb,vec3(1.0,0.68,0.13),clamp(frame+diamond*0.85+center,0.0,1.0));
	ROUGHNESS=0.88;
}
