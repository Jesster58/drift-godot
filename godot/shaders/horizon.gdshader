shader_type canvas_item;
render_mode unshaded;

// Work in two-pixel blocks, including the edges of the eclipsed planet.
void fragment() {
    vec2 p = floor(UV * vec2(312.,320.));
    vec2 q = p - vec2(156.,167.);
    float r = length(q);
    vec3 night = vec3(.022,.035,.105);
    vec3 glow = vec3(.29,.12,.42);
    vec3 c = mix(night,glow, .58 * exp(-abs(r-108.)*.024));
    c += vec3(.09,.18,.38)*exp(-abs(r-108.)*.18);
    if (r<108.) {
        float band = floor((q.y+108.)*.10)*.1;
        c = mix(vec3(.18,.104,.31),vec3(.024,.04,.115),smoothstep(0.,1.6,band));
        c += vec3(.49,.20,.32)*pow(r/108.,14.)*max(0.,-q.y/108.);
        if (mod(p.y,5.)==0.) { c *= .77; }
    }
    // A tilted ring, occluded on the far side.
    float ring = abs(q.y+.23*q.x);
    if ((r>108. || q.y+.23*q.x>0.) && ring<8.) {
        c += vec3(.07,.073,.14)*(1.-ring/8.);
        if (ring==floor(ring) || abs(ring-6.)<.6) {c+=vec3(.08,.05,.10);}
    }
    float ridge = 281.+sin(p.x*.043)*7.+sin(p.x*.13)*3.+sin(p.x*.28)*2.;
    if (p.y>ridge) { c=mix(vec3(.083,.088,.22),night,(p.y-ridge)/36.); }
    if (p.y>ridge+14.+sin(p.x*.07)*9.) { c=night; }
    COLOR=vec4(c,1.);
}
