shader_type spatial;
render_mode diffuse_burley, cull_disabled, blend_mix;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	float a=sin(pos.x*6.4+TIME*3.5+sin(pos.z*2.4));
	float b=sin(pos.z*9.0-TIME*2.8+pos.x*2.8);
	float ripple=(a+b)*.25+.5;
	float foam=smoothstep(.82,.98,ripple);
	ALBEDO=mix(vec3(.025,.20,.24),vec3(.53,.78,.83),foam*.65+ripple*.20);
	ROUGHNESS=.18;
	METALLIC=.18;
	ALPHA=.49+foam*.25;
	NORMAL=normalize(NORMAL+vec3(a*.12,b*.1,0.0));
}
