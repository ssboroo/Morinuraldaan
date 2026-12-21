shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
	float weave=sin(p.x*280.+p.z*301.)*sin(p.y*350.+p.x*23.);
	float shade=.92+.055*sin(p.x*31.+p.y*2.+p.z*27.)+.032*weave;
	float patina=.9+.1*sin(p.z*3.+p.y)*sin(p.x*7.);
	ALBEDO=vec3(.79,.685,.51)*shade*patina;
	ROUGHNESS=.93;
	BACKLIGHT=vec3(.055,.04,.02);
}