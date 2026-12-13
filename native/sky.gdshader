shader_type sky;
// Bright blue high-altitude steppe with layered soft cumulus.
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.0;float a=0.52;for(int i=0;i<5;i++){v+=a*n(p);p=p*2.05+vec2(11.7,7.3);a*=0.5;}return v;}
void sky(){
	float y=max(EYEDIR.y,0.0);
	vec3 horizon=vec3(0.59,0.77,0.91);
	vec3 top=vec3(0.055,0.31,0.65);
	vec3 skycol=mix(horizon,top,pow(y,0.48));
	vec2 uv=EYEDIR.xz/(max(y,0.045)+0.20)*2.0+vec2(0.7,2.3);
	float cloud=fbm(uv*1.4);
	float mask=smoothstep(0.52,0.69,cloud)*smoothstep(0.015,0.16,y);
	vec3 shade=mix(vec3(0.78,0.84,0.91),vec3(1.0,0.99,0.96),smoothstep(0.53,0.77,cloud));
	COLOR=mix(skycol,shade,mask);
	if(EYEDIR.y<0.0){COLOR=mix(vec3(0.36,0.43,0.39),horizon,smoothstep(-0.15,0.0,EYEDIR.y));}
}
