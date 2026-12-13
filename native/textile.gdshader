shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform vec4 textile_color:source_color=vec4(0.03,0.23,0.56,1.0);
void fragment(){
	vec2 p=UV;
	float thread=0.5+0.5*sin(p.x*330.0)*sin(p.y*240.0);
	float edge=max(step(p.x,0.06)+step(0.94,p.x),step(p.y,0.10)+step(0.92,p.y));
	vec2 q=fract(vec2(p.x*7.0,p.y*3.5))-0.5;
	float diamond=1.0-smoothstep(0.065,0.10,abs(abs(q.x)+abs(q.y)-0.27));
	float loom=step(abs(q.x),0.065)*step(abs(q.y),0.31)+step(abs(q.y),0.065)*step(abs(q.x),0.31);
	float ornament=clamp(edge+diamond*0.83+loom*0.64,0.0,1.0);
	ALBEDO=mix(textile_color.rgb*(0.78+0.24*thread),vec3(0.77,0.42,0.07)*(0.94+0.10*thread),ornament);
	ROUGHNESS=mix(0.76,0.43,ornament);
	METALLIC=ornament*0.22;
}
