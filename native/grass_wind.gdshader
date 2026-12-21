shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform sampler2D albedo_tex:source_color,filter_linear_mipmap_anisotropic;
uniform vec4 tint:source_color=vec4(1.0);
uniform float blade_height=1.0;
uniform float blade_bottom=0.0;
varying float variation;
void vertex(){
	vec3 origin=(MODEL_MATRIX*vec4(0.0,0.0,0.0,1.0)).xyz;
	float flex=clamp((VERTEX.y-blade_bottom)/max(blade_height,.001),0.0,1.0);
	float w=sin(TIME*1.7+origin.x*.22+origin.z*.17)+.35*sin(TIME*3.4+origin.z*.6);
	w*=1.0+.4*sin(origin.x*.05+origin.z*.07-TIME*.9);
	VERTEX.x+=w*blade_height*.065*flex*flex;
	VERTEX.z+=cos(TIME*1.1+origin.x*.11)*blade_height*.035*flex*flex;
	variation=.86+.14*sin(origin.x*.41+origin.z*.53);
}
void fragment(){
	vec4 src=texture(albedo_tex,UV)*tint;
	ALBEDO=src.rgb*variation;
	ALPHA=src.a;
	ALPHA_SCISSOR_THRESHOLD=.38;
	BACKLIGHT=src.rgb*.23;
	ROUGHNESS=.86;
	SPECULAR=.24;
}
