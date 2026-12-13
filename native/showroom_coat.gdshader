shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D coat_tex:source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D coat_normal:hint_normal,filter_linear_mipmap_anisotropic;
uniform sampler2D coat_rough:hint_default_white,filter_linear_mipmap_anisotropic;
uniform bool has_normal=true;
uniform bool has_rough=false;
uniform bool use_dye=false;
uniform vec4 dye:source_color=vec4(0.7,0.35,0.13,1.0);
void fragment(){
	vec3 src=texture(coat_tex,UV).rgb;
	float lum=dot(src,vec3(.299,.587,.114));
	float coat=smoothstep(.025,.13,src.r-src.b)*smoothstep(.04,.16,lum);
	vec3 toned=dye.rgb*clamp(.42+lum*1.8,.35,1.35);
	ALBEDO=use_dye?mix(src,toned,coat*.92):src;
	// A subtle, antialiased coat sheen: retain original scanned color and normal maps.
	vec2 texel=UV*vec2(360.0,780.0);
	float aa=clamp(1.0-max(length(dFdx(texel)),length(dFdy(texel))),0.0,1.0);
	float fine=sin(texel.x*6.283185+sin(texel.y*.22)*.65)*aa;
	float rough=has_rough?texture(coat_rough,UV).g:.68;
	ROUGHNESS=clamp(.52+rough*.22+fine*.025,.44,.81);
	METALLIC=0.0;
	SPECULAR=.34;
	vec3 normal=has_normal?texture(coat_normal,UV).rgb:vec3(.5,.5,1.0);
	NORMAL_MAP=clamp(normal+vec3(fine*.023,0.0,0.0),0.0,1.0);
	NORMAL_MAP_DEPTH=.88;
}
