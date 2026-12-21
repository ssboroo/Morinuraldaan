shader_type sky;
uniform sampler2D panorama:source_color,filter_linear_mipmap;
uniform vec4 weather_tint:source_color=vec4(1.0);
uniform float overcast=0.0;
uniform float golden=0.0;
uniform float cloud_quality=0.0;
uniform float night_amount=0.0;
uniform vec2 cloud_offset=vec2(0.0);
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.0;float a=0.52;for(int i=0;i<5;i++){v+=a*n(p);p=p*2.05+vec2(11.7,7.3);a*=0.5;}return v;}
float hash3(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
float noise3(vec3 p){
	vec3 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);
	float a=mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y);
	float b=mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),f.x),f.y);
	return mix(a,b,f.z);
}
float cloud_density(vec3 p){
	p.xz+=cloud_offset;
	float shape=noise3(p*.013)*.65+noise3(p*.031)*.25+noise3(p*.082)*.10;
	float layer=smoothstep(0.0,.2,p.y/240.0)*(1.0-smoothstep(.65,1.0,p.y/240.0));
	return max(0.0,shape-(.52-overcast*.13))*layer*1.7;
}
vec4 march_cloud(vec3 ray){
	float y=max(ray.y,.045);
	float start=520.0/y;
	float step_len=240.0/y/12.0;
	vec3 scatter=vec3(0.0);float tr=1.0;
	for(int i=0;i<12;i++){
		vec3 p=ray*(start+(float(i)+.5)*step_len);
		p.y-=520.0;
		float density=cloud_density(p);
		float absorb=1.0-exp(-density*step_len*.018);
		float light=clamp(.75+(density-cloud_density(p+vec3(-22,35,-16)))*1.6,.35,1.0);
		vec3 c=mix(vec3(.56,.65,.78),vec3(1.0,.95,.85),light);
		scatter+=tr*absorb*c;tr*=1.0-absorb;
		if(tr<.03)break;
	}
	return vec4(scatter,1.0-tr);
}
void sky(){
	float y=max(EYEDIR.y,0.0);
	vec3 horizon=vec3(0.56,0.73,0.88);
	vec3 top=vec3(0.045,0.26,0.62);
	vec3 skycol=mix(horizon,top,pow(y,0.46));
	vec2 uv=EYEDIR.xz/(max(y,0.045)+0.20)*2.0+vec2(0.7,2.3)+cloud_offset*.001;
	float cloud=fbm(uv*1.4);
	float mask=smoothstep(0.52,0.69,cloud)*smoothstep(0.015,0.16,y);
	vec3 shade=mix(vec3(0.78,0.84,0.91),vec3(1.0,0.99,0.96),smoothstep(0.53,0.77,cloud));
	vec3 pure=mix(skycol,shade,mask);
	if(cloud_quality>0.5 && !AT_CUBEMAP_PASS && y>0.07){vec4 volume=march_cloud(EYEDIR);pure=mix(pure,volume.rgb+skycol*(1.0-volume.a),smoothstep(.07,.18,y));}
	vec2 photo_uv=vec2(fract(SKY_COORDS.x+0.18),clamp(0.50+(SKY_COORDS.y-0.50)*2.0,0.0,1.0));
	vec3 photo=texture(panorama,photo_uv).rgb;
	photo=pow(max(photo,vec3(0.0)),vec3(0.62));
	photo=photo/(1.0+photo*0.34);
	photo=mix(photo,vec3(0.37,0.55,0.70),0.35);
	// Blend the HDR cloud layer above a continuous, depth-graded skyline.
	COLOR=mix(pure,photo,.64*smoothstep(.09,.22,y)*(1.-smoothstep(.5,.85,y)));
	vec2 dir=EYEDIR.xz;
	float high=.042+fbm(dir*4.1)*.165+fbm(dir*50.)*.027;
	float mid=.007+fbm(dir*6.2+11.)*.126;
	float low=-.026+fbm(dir*8.6+33.)*.118;
	float cloudlight=fbm(dir*vec2(14.,19.)+EYEDIR.y*11.);
	float band=fbm(dir*vec2(98.,70.)+EYEDIR.y*vec2(62.,-103.));
	float stone=smoothstep(.27,.63,band*.63+cloudlight*.37);
	float snow=smoothstep(.139,.16,high)*smoothstep(.66,.81,band*.36+cloudlight*.28+EYEDIR.y*2.6);
	vec3 haze=mix(vec3(.54,.68,.78),vec3(.94,.77,.60),golden);
	COLOR=mix(COLOR,haze,.62*(1.-smoothstep(.02,.22,y)));
	vec3 peaks=mix(vec3(.17,.255,.34),vec3(.33,.416,.47),stone);
	peaks=mix(peaks,vec3(.75,.80,.83),snow*.84);
	COLOR=mix(COLOR,mix(peaks,haze,.32),1.-smoothstep(high-.001,high+.001,EYEDIR.y));
	vec3 ridge=mix(vec3(.12,.21,.248),vec3(.23,.285,.28),cloudlight);
	COLOR=mix(COLOR,mix(ridge,haze,.22),1.-smoothstep(mid-.001,mid+.001,EYEDIR.y));
	COLOR=mix(COLOR,mix(vec3(.111,.19,.148),vec3(.26,.315,.231),stone),1.-smoothstep(low-.001,low+.001,EYEDIR.y));
	COLOR=mix(COLOR,vec3(.53,.59,.65)*(0.85+cloud*.25),overcast);
	COLOR=mix(COLOR,vec3(.98,.48,.19),golden*(1.0-smoothstep(0.0,.58,y))*.62);
	COLOR*=mix(vec3(1.0),weather_tint.rgb,.22);
	vec2 star_grid=floor(SKY_COORDS*vec2(1300.0,650.0));
	float star=step(.9985,h(star_grid))*smoothstep(.05,.4,y);
	vec3 night_col=mix(vec3(.045,.07,.13),vec3(.008,.015,.05),y)+star*.8;
	float moon=smoothstep(.9994,.9998,dot(EYEDIR,normalize(vec3(.4,.55,-.65))));
	COLOR=mix(COLOR,night_col+moon*vec3(.72,.79,.94),night_amount);
	
}
