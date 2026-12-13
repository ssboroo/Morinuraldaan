shader_type spatial;
render_mode diffuse_burley;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	float w = sin(pos.x*3.1+TIME*2.8)+sin(pos.z*4.0-TIME*3.5);
	ALBEDO=mix(vec3(0.035,0.16,0.18),vec3(0.16,0.36,0.40),w*0.25+0.5);
	ROUGHNESS=0.23;
	METALLIC=0.15;
}
