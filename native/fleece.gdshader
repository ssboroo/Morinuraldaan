shader_type spatial;
uniform vec4 wool:source_color;
uniform bool curly;
varying vec3 pos;
void vertex(){pos=VERTEX;}
float scramble(vec3 p){
	p=fract(p*.1031);
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float tufts(vec3 v) {
	vec3 i=floor(v),u=fract(v);
	u=u*u*(3.-2.*u);
	vec3 x=vec3(1,0,0),y=x.zxy,z=x.yzx;
	return mix(mix(mix(scramble(i),scramble(i+x),u.x),mix(scramble(i+y),scramble(i+x+y),u.x),u.y),
		mix(mix(scramble(i+z),scramble(i+x+z),u.x),mix(scramble(i+y+z),scramble(i+x+y+z),u.x),u.y),u.z);
}
void fragment(){
	vec3 coord=pos*(curly?vec3(31.):vec3(12.,6.,16.));
	float locks=tufts(coord);
	float fur=tufts(coord*(curly?vec3(2.4):vec3(6.,1.,4.))+locks);
	float detail=1.-smoothstep(.007,.04,length(fwidth(pos)));
	float variation=(locks-.5)*.26+(fur-.5)*.21;
	ALBEDO=wool.rgb*(.92+variation*detail)*(.86+.14*smoothstep(-.21,.16,pos.y));
	SPECULAR=.16;
	ROUGHNESS=.92;
	RIM=.095;
	RIM_TINT=.82;
}