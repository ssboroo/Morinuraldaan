shader_type canvas_item;
void fragment(){
	vec2 uv=UV;
	float wave=sin(uv.x*9.0+TIME*2.6);
	float shade=.86+.14*cos(uv.x*9.0+TIME*2.6);
	COLOR=vec4(texture(TEXTURE,uv).rgb*shade,texture(TEXTURE,uv).a);
}
