shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_texture : hint_screen_texture,repeat_disable,filter_linear_mipmap;
uniform vec4 tint:source_color=vec4(0.051,0.067,0.090,0.76);
uniform vec4 border:source_color=vec4(0.96,0.65,0.14,0.45);
uniform float blur_lod:hint_range(0.0,6.0)=3.0;
uniform float bevel=0.025;
void fragment(){
	vec2 u=UV;
	float cut=min(min(u.x+u.y,2.0-u.x-u.y),min(u.x+1.0-u.y,1.0-u.x+u.y));
	float mask=smoothstep(bevel,bevel+.004,cut);
	vec2 px=SCREEN_PIXEL_SIZE;
	vec3 back=textureLod(screen_texture,SCREEN_UV,blur_lod).rgb;
	float edge=min(min(u.x,1.0-u.x),min(u.y,1.0-u.y));
	float outline=1.0-smoothstep(.002,.008,edge);
	outline=max(outline,1.0-smoothstep(bevel+.002,bevel+.011,cut));
	vec3 glass=mix(back,tint.rgb,tint.a);
	COLOR=vec4(mix(glass,border.rgb,outline*border.a),mask);
}
