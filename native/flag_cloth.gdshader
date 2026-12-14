shader_type spatial;
render_mode cull_disabled;
uniform sampler2D flag_image:source_color,filter_linear_mipmap;
void vertex(){
	VERTEX.z+=sin(TIME*3.2+UV.x*7.0+UV.y*.8)*.15*UV.x;
}
void fragment(){
	ALBEDO=texture(flag_image,UV).rgb;
	ROUGHNESS=.84;
}
