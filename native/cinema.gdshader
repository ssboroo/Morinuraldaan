shader_type canvas_item;
uniform sampler2D frame_texture:hint_screen_texture,filter_linear_mipmap;
void fragment(){
	vec2 uv=SCREEN_UV;
	vec3 c=texture(frame_texture,uv).rgb;
	float l=dot(c,vec3(.2126,.7152,.0722));
	c=mix(vec3(l),c,1.03);
	c=(c-0.5)*1.035+0.5;
	float vignette=1.0-0.14*smoothstep(0.23,0.75,length((uv-0.5)*vec2(1.0,0.8)));
	c*=vignette;
	COLOR=vec4(clamp(c,0.0,1.0),1.0);
}
