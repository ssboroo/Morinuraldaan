shader_type spatial;
varying vec3 p;
void vertex(){p=VERTEX;}
float noise(vec2 v){
	vec2 i=floor(v),a=fract(v);
	vec4 n=dot(i,vec2(1,73))+vec4(0,1,73,74);
	vec4 r=fract(sin(n)*4158.334);
	return mix(mix(r.x,r.y,a.x),mix(r.z,r.w,a.x),a.y);
}
void fragment(){
	vec2 v=vec2(p.x+p.z,p.y+.034*sin(p.z*4.6+p.x*3.));
	float f=noise(v*vec2(4,146)+noise(v*vec2(12,7))*3.);
	float dry=noise(v*vec2(7,25));
	float fine=1.-smoothstep(.004,.03,length(fwidth(v)));
	ALBEDO=mix(vec3(.245,.096,.027),vec3(.85,.587,.235),clamp(.45+(f-.5)*fine+.46*(dry-.5),0.,1.));
	ROUGHNESS=.91;
}
