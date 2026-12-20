shader_type spatial;
render_mode unshaded;
uniform float daylight = 0.0;
uniform float wetness = 1.0;
varying vec3 world;
float hash(vec2 p) {
	vec3 v=fract(p.xyx*vec3(.1031,.1030,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void vertex() {
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 p=world.xz;
	float grain=hash(floor(p*53.));
	float ripple=hash(floor(p*vec2(4.,38.)));
	vec2 drift=p+vec2(.38*ripple-.19,.17*grain);
	vec3 view=normalize(world-CAMERA_POSITION_WORLD);
	float fresnel=pow(1.-abs(view.y),2.);
	vec2 mirror=drift+view.xz*3.6/max(.08,-view.y);
	vec3 color=mix(vec3(.054,.092,.125),vec3(.23,.275,.298),daylight);
	float ax=abs(p.x);
	color+=vec3(.04,.065,.09)*(grain+.26*ripple);
	color*=.88+.12*sin(2.6*p.x+sin(p.y*1.6));
	float pools=0.;
	for(int j=-1;j<=1;j++){
		float s=float(j);
		if(j==0){continue;}
		vec2 closest=vec2(3.28*s,4.+14.*round((p.y-4.)/14.));
		vec2 delta=mirror-closest;
		float glow=1./(1.+.65*delta.x*delta.x+.075*delta.y*delta.y);
		float trail=exp(-abs(drift.x-s*2.85)*1.5)*(.6+.4*sin(drift.y*.45));
		vec3 hue=mix(vec3(1.,.63,.24),vec3(1.,.04,.18),step(.0,s));
		color+=hue*(glow+.46*trail)*(.24+.78*ripple)*wetness;
		pools+=max(0.,1.-length(p-closest)*.23);
	}
	color+=vec3(.15,.093,.05)*pools;
	color+=vec3(.12,.19,.25)*fresnel*wetness*(.3+ripple);
	ALBEDO=color;
}
