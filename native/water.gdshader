shader_type spatial;
render_mode diffuse_burley, cull_disabled, blend_mix;
varying vec3 pos;
void vertex(){
	VERTEX.y+=.023*sin(VERTEX.x*2.1+TIME*1.8)+.014*cos(VERTEX.z*3.7-TIME);
	pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	float a=sin(pos.x*6.4+TIME*3.5+sin(pos.z*2.4));
	float b=sin(pos.z*9.0-TIME*2.8+pos.x*2.8);
	float ripple=(a+b)*.25+.5;
	float shore=smoothstep(.34,.49,abs(UV.y-.5));
	float foam=smoothstep(.76,.98,ripple+shore*.13)*(.25+.75*shore);
	ALBEDO=mix(vec3(.025,.20,.24),vec3(.53,.78,.83),foam*.65+ripple*.20);
	ROUGHNESS=.18;
	METALLIC=.18;
	float rim=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
	ALBEDO+=vec3(.20,.26,.30)*rim;
	ALPHA=(.58+foam*.25+rim*.2)*(1.-.65*shore);
	NORMAL=normalize(NORMAL+vec3(a*.12,b*.1,0.0));
}
