shader_type spatial;
render_mode unshaded;
uniform sampler2D surface_map : source_color, filter_linear_mipmap;
uniform vec3 rim : source_color;
uniform bool star;
uniform bool pluto;
void fragment(){
 vec3 tex = texture(surface_map,UV).rgb;
 if (pluto && UV.y > 0.60 && max(tex.r,max(tex.g,tex.b)) < 0.045) { tex = vec3(0.13,0.18,0.24); }
 float edge = pow(1.0-max(0.0,dot(NORMAL,VIEW)),3.0);
 float light = max(0.0,dot(NORMAL,normalize(vec3(-0.75,0.54,0.48))));
 ALBEDO = star ? tex*1.35+vec3(0.22,0.07,0.0) : tex*(0.14+1.22*sqrt(light))+rim*edge*0.83;
}
