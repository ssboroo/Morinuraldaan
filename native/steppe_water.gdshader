shader_type spatial;
render_mode diffuse_burley,cull_disabled,blend_mix;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	vec2 p=world.xz;
	float a=sin(p.x*5.2+p.y*2.4+TIME*1.8);
	float b=sin(p.x*2.8-p.y*7.1-TIME*2.6);
	float c=sin(p.x*13.0+p.y*9.0+TIME*3.6);
	float edge=abs(p.x-(48.0*sin(p.y*.008)+20.0*sin(p.y*.019)));
	float shore=smoothstep(6.8,10.0,edge);
	float foam=shore*smoothstep(.58,.94,(a+b+c)/6.0+.5);
	NORMAL=normalize(NORMAL+vec3(a*.075,b*.05,c*.035));
	float fresnel=pow(1.0-max(0.0,dot(normalize(NORMAL),normalize(VIEW))),4.0);
	vec3 depth=mix(vec3(.045,.17,.18),vec3(.17,.35,.32),shore);
	ALBEDO=mix(mix(depth,vec3(.55,.74,.81),fresnel*.64),vec3(.83,.91,.87),foam*.65);
	ROUGHNESS=.14+foam*.30;
	METALLIC=.06;
	SPECULAR=.68;
	ALPHA=mix(.68,.94,fresnel);
}
