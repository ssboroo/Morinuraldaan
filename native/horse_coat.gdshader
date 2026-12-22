shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D coat_tex:source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D coat_normal:hint_normal,filter_linear_mipmap_anisotropic;
uniform vec4 dye:source_color=vec4(.6,.25,.1,1.);
uniform bool painted=false;
uniform float effort=0.;
uniform float breath=0.;
uniform float variant_tint=0.;
uniform float stride_phase=0.;
varying float local_y;
void vertex(){
	local_y=VERTEX.y;
	float body=smoothstep(.47,.84,local_y)*(1.-smoothstep(1.21,1.52,local_y));
	VERTEX+=NORMAL*body*(effort*.003*sin(stride_phase*6.283+VERTEX.z*5.)+breath*.0025);
}
void fragment(){
	vec3 src=texture(coat_tex,UV).rgb;
	float luma=dot(src,vec3(.299,.587,.114));
	// Preserve muzzle, white markings and the shading of the imported coat.
	float shade=.36+.69*smoothstep(.01,.92,luma);
	// Vertex paint carries the dark muzzle, tendons, dapples and leg markings.
	vec3 pigment=painted ? COLOR.rgb : vec3(1.);
	float peak=max(pigment.r,max(pigment.g,pigment.b));
	float tone=pow(max(.001,peak),.34);
	vec3 base=mix(dye.rgb,vec3(.08,.034,.018),.06)*shade;
	base*=mix(vec3(.16),mix(vec3(.79,.94,.87),vec3(.945,.827,.92),smoothstep(.36,.73,dye.g)),tone);
	base*=mix(vec3(1.),pigment/max(.001,peak),.22);
	float pale=smoothstep(.41,.75,dye.g);
	base=mix(base,vec3(dot(base,vec3(.4,.4,.2)))*vec3(1.11,1.,.89),pale*.5);
	float socks=1.-smoothstep(.28,.72,local_y);
	base=mix(base,base*.26+vec3(.013,.011,.01),socks*.91);
	float hair=sin(UV.x*1470.+sin(UV.y*470.)*2.1+UV.y*717.);
	float detail=1.-smoothstep(.00045,.0024,length(fwidth(UV)));
	ALBEDO=base*(1.+.046*hair*detail)*(1.-.10*effort);
	NORMAL_MAP=texture(coat_normal,UV).rgb;
	NORMAL_MAP_DEPTH=.74;
	ROUGHNESS=clamp(.57+.11*shade-.14*effort+hair*.035*detail,.4,.77);
	SPECULAR=.26+.085*effort;
	RIM=.05;
	RIM_TINT=.63;
}