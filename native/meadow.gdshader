shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform vec4 green:source_color=vec4(0.35,0.50,0.14,1.0);
varying float blade_height;
void vertex(){
	blade_height=VERTEX.y;
	vec3 wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	float gust=sin(TIME*2.3+wp.x*0.7+wp.z*0.19)*0.07+sin(TIME*3.7+wp.z*0.5)*0.04;
	VERTEX.x+=gust*pow(max(VERTEX.y,0.0),1.5)*4.0;
	VERTEX.z+=gust*max(VERTEX.y,0.0)*0.8;
}
void fragment(){
	vec3 base=mix(green.rgb*0.63,green.rgb*1.2,clamp(blade_height*2.4,0.0,1.0));
	ALBEDO=base*COLOR.rgb;
	NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(0.,1.,0.)*.72+NORMAL*.28);
	ROUGHNESS=0.84;
	BACKLIGHT=vec3(0.069,0.05,0.009);
}
