shader_type sky;
uniform sampler2D panorama:source_color,filter_linear_mipmap;
uniform vec4 weather_tint:source_color=vec4(1.0);
uniform float overcast=0.0;
uniform float golden=0.0;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.0;float a=0.52;for(int i=0;i<5;i++){v+=a*n(p);p=p*2.05+vec2(11.7,7.3);a*=0.5;}return v;}
void sky(){
	float y=max(EYEDIR.y,0.0);
	vec3 horizon=vec3(0.56,0.73,0.88);
	vec3 top=vec3(0.045,0.26,0.62);
	vec3 skycol=mix(horizon,top,pow(y,0.46));
	vec2 uv=EYEDIR.xz/(max(y,0.045)+0.20)*2.0+vec2(0.7,2.3);
	float cloud=fbm(uv*1.4);
	float mask=smoothstep(0.52,0.69,cloud)*smoothstep(0.015,0.16,y);
	vec3 shade=mix(vec3(0.78,0.84,0.91),vec3(1.0,0.99,0.96),smoothstep(0.53,0.77,cloud));
	vec3 pure=mix(skycol,shade,mask);
	vec2 photo_uv=vec2(fract(SKY_COORDS.x+0.18),clamp(0.50+(SKY_COORDS.y-0.50)*2.0,0.0,1.0));
	vec3 photo=texture(panorama,photo_uv).rgb;
	photo=pow(max(photo,vec3(0.0)),vec3(0.62));
	photo=photo/(1.0+photo*0.34);
	photo=mix(photo,vec3(0.37,0.55,0.70),0.35);
	float mountains=(1.0-smoothstep(0.12,0.30,y))*0.96;
	COLOR=mix(pure,photo,mountains);
	COLOR=mix(COLOR,vec3(.53,.59,.65)*(0.85+cloud*.25),overcast);
	COLOR=mix(COLOR,vec3(.98,.48,.19),golden*(1.0-smoothstep(0.0,.58,y))*.62);
	COLOR*=mix(vec3(1.0),weather_tint.rgb,.22);
	if(EYEDIR.y<0.0){COLOR=mix(vec3(0.26,0.32,0.22),photo,smoothstep(-0.20,0.0,EYEDIR.y));}
}
