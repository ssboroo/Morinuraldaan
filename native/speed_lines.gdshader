shader_type canvas_item;
render_mode unshaded;
uniform float intensity : hint_range(0.0,1.0) = 0.0;
uniform vec4 line_color : source_color = vec4(0.93,0.98,1.0,0.55);
float hash(float n){return fract(sin(n*78.233)*43758.5453);}
void fragment(){
	vec2 p=(UV-vec2(0.5))*vec2(1.6,1.0);
	float r=length(p);
	float a=atan(p.y,p.x);
	float sector=(a+3.14159265)*43.0;
	float id=floor(sector);
	float angle=abs(fract(sector)-.5);
	float edge=smoothstep(.36,.73,r);
	float streak=(1.0-smoothstep(0.0,.08,angle));
	float flow=fract(r*3.3-TIME*(1.8+hash(id)*2.0)+hash(id+4.0));
	float dash=smoothstep(.05,.22,flow)*(1.0-smoothstep(.62,.94,flow));
	float alpha=edge*streak*dash*intensity*(.2+hash(id)*.65);
	COLOR=vec4(line_color.rgb,alpha*line_color.a);
}
