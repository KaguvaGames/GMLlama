// The inn: everything is made of distances (a ray walks until it touches something), so nothing here is a picture or a model
precision highp float;
varying vec2 v_uv;
uniform vec4 u_view;  // width / height, seconds, camera to the side, camera up
uniform vec4 u_face;  // mouth open 0..1, smile -1..1, brows -1 worried .. 1 angry, eyes open 0..1
uniform vec4 u_head;  // turned to the side, nodding, tilted, looking to the side
uniform vec4 u_light; // candles, moonlight, red, how far she leans forward
uniform vec4 u_cam;   // the camera: moved sideways, moved up, distance (1 as usual, 0.5 half as far), turned round her (sideways, the camera only)
uniform vec4 u_who;   // 0 Mara the bear .. 1 Grim the badger, how far the room key has slid to the traveller, -, -

float g_mat;

float smin(float a, float b, float k)
{
    float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
    return mix(b, a, h) - k * h * (1.0 - h);
}
float hash1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float value2(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash1(i), hash1(i + vec2(1.0, 0.0)), f.x), mix(hash1(i + vec2(0.0, 1.0)), hash1(i + vec2(1.0, 1.0)), f.x), f.y);
}
float grain3(vec2 p) { return value2(p) * 0.5 + value2(p * 2.3 + 1.7) * 0.3 + value2(p * 5.1 + 4.1) * 0.2; }
mat2 turn(float a)
{
    float c = cos(a);
    float s = sin(a);
    return mat2(c, -s, s, c);
}
float box(vec3 p, vec3 b, float r)
{
    vec3 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r;
}
float can(vec3 p, float h, float r, float e)
{
    vec2 d = abs(vec2(length(p.xz), p.y)) - vec2(r, h) + e;
    return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)) - e;
}
float stick(vec3 p, vec3 a, vec3 b, float r1, float r2)
{
    vec3 pa = p - a;
    vec3 ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
    return length(pa - ba * h) - mix(r1, r2, h);
}
float egg(vec3 p, vec3 r)
{
    float k0 = length(p / r);
    float k1 = length(p / (r * r));
    return k0 * (k0 - 1.0) / k1;
}
void take(inout float d, float n, float m)
{
    if (n < d) { d = n; g_mat = m; }
}

vec3 to_head(vec3 p)
{
    p -= vec3(0.0, 1.62, 0.42 - 0.22 * u_light.w);   // the caller lowers her by 0.13
    p.xz = turn(u_head.x) * p.xz;
    p.yz = turn(u_head.y) * p.yz;
    p.xy = turn(u_head.z) * p.xy;
    return p;
}

// 1 fur, 2 light fur, 3 nose, 4 eye, 5 mouth, 6 dress, 7 apron, 20 tongue
float bear(vec3 p)
{
    p.y += 0.13;
    float d = 1e5;
    float lean = 0.22 * u_light.w;
    vec3 b = p - vec3(0.0, 0.62, 0.72 - lean * 0.5);
    float breath = 0.012 * sin(u_view.y * 1.7);
    float body = egg(b, vec3(0.60 + breath, 0.74, 0.46 + breath));
    // the shoulders and the sleeves; the paws rest on the counter
    vec3 a = vec3(abs(p.x), p.y, p.z);
    float arm = stick(a, vec3(0.46, 1.00, 0.66 - lean * 0.6), vec3(0.74, 0.62, 0.34), 0.19, 0.155);
    arm = smin(arm, stick(a, vec3(0.74, 0.62, 0.34), vec3(0.60, 0.585, -0.06), 0.155, 0.135), 0.05);
    float cloth = smin(body, arm, 0.10);
    take(d, cloth, 6.0);
    float paw = smin(length(a - vec3(0.565, 0.555, -0.20)) - 0.130, length(a - vec3(0.50, 0.520, -0.295)) - 0.055, 0.05);
    paw = smin(paw, length(a - vec3(0.575, 0.520, -0.330)) - 0.055, 0.04);
    paw = smin(paw, length(a - vec3(0.645, 0.520, -0.295)) - 0.055, 0.04);
    take(d, paw, 1.0);
    vec3 u = a - vec3(0.60, 0.60, -0.045);
    u.yz = turn(1.45) * u.yz;
    take(d, can(u, 0.035, 0.158, 0.025), 7.0);
    // apron with a bib
    float bib = max(body - 0.022, box(b - vec3(0.0, 0.0, -0.4), vec3(0.30, 0.42, 0.30), 0.08));
    take(d, bib, 7.0);
    take(d, length(b - vec3(0.0, 0.49, -0.375 + 0.03)) - 0.035, 8.0);

    vec3 h = to_head(p);
    vec3 s = vec3(abs(h.x), h.y, h.z);
    float skull = egg(h, vec3(0.47, 0.43, 0.42));
    skull = smin(skull, length(s - vec3(0.23, -0.16, -0.17)) - 0.205, 0.10);                  // cheeks
    skull = smin(skull, egg(h - vec3(0.0, 0.36, -0.05), vec3(0.13, 0.09, 0.12)), 0.09);       // a tuft
    float ear = max(length(s - vec3(0.36, 0.36, 0.05)) - 0.155, -(length(s - vec3(0.38, 0.38, -0.09)) - 0.10));
    skull = smin(skull, ear, 0.045);
    take(d, skull, 1.0);
    take(d, max(length(s - vec3(0.365, 0.365, 0.035)) - 0.125, -(length(s - vec3(0.38, 0.38, -0.11)) - 0.10)), 2.0);
    // the muzzle, and the jaw that opens
    float open = u_face.x;
    vec3 m = h - vec3(0.0, -0.13, -0.385);
    float muzzle = egg(m, vec3(0.215, 0.145, 0.20));
    vec3 j = h - vec3(0.0, -0.225 - 0.075 * open, -0.345 + 0.02 * open);
    float jaw = egg(j, vec3(0.155, 0.085 + 0.02 * open, 0.165));
    float snout = smin(muzzle, jaw, 0.035);
    // the mouth is cut out: a curved line that opens
    float wide = 0.135 + 0.03 * u_face.y;
    float curve = m.y + 0.075 - (2.6 * u_face.y + 0.5) * m.x * m.x + 0.035 * open;
    float cut = max(max(abs(curve) - 0.0075 - 0.055 * open * (1.0 - m.x * m.x / (wide * wide)), abs(m.x) - wide), m.z + 0.02);
    snout = max(snout, -cut);
    take(d, smin(snout, skull + 0.012, 0.03), snout < skull + 0.01 ? 2.0 : 1.0);
    take(d, egg(m - vec3(0.0, -0.06 - 0.03 * open, 0.045), vec3(0.15, 0.10, 0.16)), 5.0);
    take(d, egg(m - vec3(0.0, -0.105 - 0.050 * open, 0.015), vec3(0.075, 0.020, 0.085)), 20.0);
    take(d, egg(m - vec3(0.0, 0.085, -0.165), vec3(0.082, 0.058, 0.055)), 3.0);
    // eyes, lids and brows
    vec3 e = s - vec3(0.165, 0.055, -0.335);
    take(d, length(e) - 0.082, 4.0);
    float up = mix(-0.075, 0.085, u_face.w);
    float lid = max(length(e) - 0.093, -(e.y - up + 0.25 * e.x * clamp(-u_face.z, 0.0, 1.0) - 0.30 * e.x * clamp(u_face.z, 0.0, 1.0)));
    take(d, lid, 1.0);
    float low = max(length(e) - 0.092, e.y + 0.062 - 0.035 * max(u_face.y, 0.0));
    take(d, low, 1.0);
    vec3 w = s - vec3(0.165, 0.175 + 0.03 * u_face.w - 0.03 * max(u_face.z, 0.0), -0.365);
    w.xy = turn(0.42 * u_face.z) * w.xy;
    take(d, box(w, vec3(0.075, 0.014, 0.03), 0.013), 9.0);
    return d;
}

// 10 wood, 11 planks, 12 glass, 13 wax, 14 flame, 15 iron, 16 bread, 17 clay, 18 window, 19 stone
float inn(vec3 p)
{
    float d = 1e5;
    take(d, 2.75 - p.z, 11.0);
    take(d, box(p - vec3(0.0, 0.26, -0.42), vec3(4.0, 0.075, 0.50), 0.03), 10.0);             // the counter
    take(d, box(p - vec3(0.0, -0.5, -0.36), vec3(4.0, 0.72, 0.38), 0.02), 11.0);
    // beams
    vec3 q = p - vec3(0.0, 3.05, 0.0);
    q.x = mod(p.x + 0.9, 1.8) - 0.9;
    take(d, box(q, vec3(0.12, 0.13, 4.0), 0.03), 10.0);
    // shelves with bottles and jars on the left
    if (p.z > 1.6 && p.x < 0.95)
    {
        float row = clamp(floor((p.y - 0.85) / 0.72), 0.0, 2.0);
        take(d, box(vec3(p.x + 1.35, p.y - 0.85 - row * 0.72, p.z - 2.48), vec3(2.25, 0.035, 0.25), 0.012), 10.0);
        float cell = floor(p.x / 0.27);
        float r = hash1(vec2(cell, row));
        vec3 o = vec3(p.x - (cell + 0.5) * 0.27, p.y - 0.885 - row * 0.72, p.z - 2.42 - 0.06 * r);
        if (cell < 2.5)
        {
            if (r < 0.68)
            {
                float tall = 0.13 + 0.07 * fract(r * 7.0);
                float rad = 0.062 + 0.028 * fract(r * 13.0);
                float bottle = can(o - vec3(0.0, tall, 0.0), tall, rad, 0.03);
                bottle = smin(bottle, can(o - vec3(0.0, tall * 2.0 + 0.05, 0.0), 0.075, 0.023, 0.008), 0.045);
                take(d, bottle * 0.9, 12.0);
            }
            else if (r < 0.86) take(d, smin(egg(o - vec3(0.0, 0.10, 0.0), vec3(0.105, 0.115, 0.105)), can(o - vec3(0.0, 0.21, 0.0), 0.03, 0.06, 0.01), 0.03) * 0.9, 17.0);
            else take(d, box(o - vec3(0.0, 0.13, 0.0), vec3(0.055, 0.13, 0.085), 0.01) * 0.9, 21.0);
        }
        d = min(d, max(0.06, abs(o.x) - 0.135 + 0.12));
    }
    // window on the right, with a frame
    vec3 v = p - vec3(1.95, 1.62, 2.72);
    take(d, box(v, vec3(0.52, 0.62, 0.02), 0.01), 18.0);
    float frame = max(box(v, vec3(0.62, 0.72, 0.09), 0.02), -box(v, vec3(0.50, 0.60, 0.3), 0.01));
    frame = min(frame, min(box(v, vec3(0.022, 0.62, 0.05), 0.01), box(v, vec3(0.52, 0.022, 0.05), 0.01)));
    take(d, frame, 10.0);
    // a barrel in the corner
    vec3 k = p - vec3(-2.05, 0.30, 1.35);
    float belly = 0.50 - 0.16 * k.y * k.y;
    take(d, max(length(k.xz) - belly, abs(k.y) - 0.72) * 0.85, 22.0);
    // on the counter: two candles, bread, a mug
    vec3 c1 = p - vec3(-1.22, 0.335, -0.42);
    take(d, can(c1 - vec3(0.0, 0.17, 0.0), 0.17, 0.062, 0.02), 13.0);
    take(d, can(c1 - vec3(0.0, 0.012, 0.0), 0.016, 0.15, 0.012), 15.0);
    vec3 c2 = p - vec3(1.42, 0.335, -0.28);
    take(d, can(c2 - vec3(0.0, 0.11, 0.0), 0.11, 0.07, 0.02), 13.0);
    take(d, can(c2 - vec3(0.0, 0.012, 0.0), 0.016, 0.15, 0.012), 15.0);
    vec3 l = p - vec3(1.02, 0.40, -0.55);
    l.xz = turn(0.5) * l.xz;
    take(d, egg(l, vec3(0.23, 0.115, 0.135)), 16.0);
    vec3 g = p - vec3(-0.98, 0.335, -0.66);
    float mug = max(can(g - vec3(0.0, 0.115, 0.0), 0.115, 0.095, 0.015), -can(g - vec3(0.0, 0.16, 0.0), 0.12, 0.078, 0.01));
    vec3 hd = g - vec3(0.115, 0.115, 0.0);
    mug = min(mug, length(vec2(length(hd.xy) - 0.055, hd.z)) - 0.016);
    take(d, mug, 17.0);
    // the lantern that hangs from the beam
    vec3 n = p - vec3(-0.0 + 0.95, 2.42, 0.9);
    n.xy = turn(0.05 * sin(u_view.y * 1.1)) * n.xy;
    take(d, can(n - vec3(0.0, 0.16, 0.0), 0.02, 0.13, 0.01), 15.0);
    take(d, can(n + vec3(0.0, 0.15, 0.0), 0.02, 0.13, 0.01), 15.0);
    take(d, can(n - vec3(0.0, 0.45, 0.0), 0.3, 0.008, 0.004), 15.0);
    take(d, length(n) - 0.085, 14.0);
    // the room key: it lies by her right paw and slides across the counter to the traveller
    vec3 kp = p - mix(vec3(0.30, 0.355, -0.40), vec3(0.02, 0.355, -0.56), u_who.y);
    if (dot(kp, kp) < 0.16)
    {
        kp.xz = turn(0.55 + 1.9 * u_who.y) * kp.xz;
        kp /= 1.6;
        float key = length(vec2(length(kp.xz - vec2(-0.085, 0.0)) - 0.042, kp.y)) - 0.013;
        key = min(key, box(kp - vec3(0.035, 0.0, 0.0), vec3(0.085, 0.011, 0.011), 0.006));
        key = min(key, box(kp - vec3(0.095, 0.0, 0.022), vec3(0.012, 0.010, 0.022), 0.004));
        key = min(key, box(kp - vec3(0.062, 0.0, 0.017), vec3(0.010, 0.010, 0.016), 0.004));
        take(d, key * 1.6, 23.0);
    }
    return d;
}

float map(vec3 p)
{
    float d = inn(p);
    float near = length(p - vec3(0.0, 0.92, 0.35)) - 1.25;
    if (near > 0.35) return min(d, near);
    float keep = g_mat;
    float b = bear(p);
    if (b < d) return b;
    g_mat = keep;
    return d;
}
vec3 normal(vec3 p)
{
    vec2 e = vec2(0.0012, -0.0012);
    return normalize(e.xyy * map(p + e.xyy) + e.yyx * map(p + e.yyx) + e.yxy * map(p + e.yxy) + e.xxx * map(p + e.xxx));
}
float shadow(vec3 p, vec3 to, float far)
{
    float t = 0.05;
    float r = 1.0;
    for (int i = 0; i < 18; i++)
    {
        float h = map(p + to * t);
        r = min(r, 9.0 * h / t);
        t += clamp(h, 0.03, 0.30);
        if (r < 0.01 || t > far) break;
    }
    return clamp(r, 0.0, 1.0);
}
float flicker(float n) { return 0.88 + 0.12 * value2(vec2(u_view.y * 5.0, n)) + 0.05 * sin(u_view.y * 13.0 + n * 7.0); }

vec3 lamp(vec3 p, vec3 n, vec3 v, vec3 at, vec3 colour, float shine, float dark)
{
    vec3 l = at - p;
    float r = length(l);
    l /= r;
    float dif = max(dot(n, l) * 0.8 + 0.2, 0.0);
    float spe = pow(max(dot(n, normalize(l - v)), 0.0), 40.0) * shine;
    return colour * (dif + spe * 2.0) * dark / (0.25 + r * r);
}
vec3 flame(vec3 o, vec3 d, vec3 at, float hit, float n)
{
    // drawn over the picture: a teardrop and its glow
    float t = dot(at - o, d);
    vec3 q = o + d * t - at;
    float wave = 0.018 * sin(u_view.y * 9.0 + n * 3.0 + q.y * 20.0);
    float w = 0.030 * (1.0 - smoothstep(-0.02, 0.15, q.y)) + 0.004;
    float core = smoothstep(w, w * 0.25, abs(length(q.xz) - 0.0) + abs(wave) * smoothstep(0.0, 0.12, q.y)) * smoothstep(-0.055, -0.02, q.y) * smoothstep(0.14, 0.05, q.y);
    float halo = 0.010 / (0.012 + dot(q, q) * 3.0);
    float seen = step(t, hit + 0.12);
    return (vec3(1.0, 0.75, 0.32) * core * 3.0 + vec3(1.0, 0.45, 0.12) * halo * 0.30) * seen * flicker(n);
}

void main()
{
    vec2 s = (v_uv * 2.0 - 1.0) * vec2(u_view.x, -1.0);
    vec3 at = vec3(u_view.z * 0.25 + u_cam.x, 1.20 + u_cam.y, 0.4);
    vec3 o = vec3(u_view.z + u_cam.x, 1.42 + u_view.w + u_cam.y, -4.1);
    o = at + (o - at) * u_cam.z;
    o.xz = at.xz + turn(-u_cam.w) * (o.xz - at.xz);
    vec3 look = normalize(at - o);
    vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), look));
    vec3 d = normalize(look * 2.75 + right * s.x + cross(look, right) * s.y);
    float t = 2.6 * min(u_cam.z, 1.0) * 0.9;
    float h = 1.0;
    for (int i = 0; i < 96; i++)
    {
        h = map(o + d * t);
        if (h < 0.0006 * t || t > 9.0) break;
        t += h * 0.92;
    }
    vec3 p = o + d * t;
    map(p);
    float m = g_mat;
    vec3 n = normal(p);
    vec3 c = vec3(0.3);
    float shine = 0.08;
    float fuzz = 0.0;
    vec3 glow = vec3(0.0);
    float grim = u_who.x;
    if (m < 1.5)
    {
        c = mix(vec3(0.36, 0.185, 0.085), vec3(0.11, 0.105, 0.11), grim) * (0.8 + 0.4 * value2(p.xy * 60.0 + p.z * 30.0));
        // a badger's white stripes over the head
        if (grim > 0.0)
        {
            vec3 q = to_head(p + vec3(0.0, 0.13, 0.0));
            float stripe = smoothstep(0.085, 0.060, abs(q.x)) * smoothstep(-0.20, -0.10, q.y);
            stripe = max(stripe, smoothstep(0.05, 0.03, abs(abs(q.x) - 0.30 + 0.25 * q.y)) * step(-0.25, q.y) * step(q.y, 0.30) * step(q.z, 0.0));
            c = mix(c, vec3(0.80, 0.78, 0.74) * (0.85 + 0.3 * value2(p.xy * 60.0)), stripe * grim);
        }
        fuzz = 0.8;
        shine = 0.03;
    }
    else if (m < 2.5) { c = mix(vec3(0.70, 0.50, 0.31), vec3(0.78, 0.76, 0.72), grim) * (0.88 + 0.24 * value2(p.xy * 60.0)); fuzz = 0.5; shine = 0.03; }
    else if (m < 3.5) { c = vec3(0.035, 0.022, 0.02); shine = 1.4; }
    else if (m < 4.5)
    {
        vec3 q = to_head(p + vec3(0.0, 0.13, 0.0));
        float side = q.x < 0.0 ? -1.0 : 1.0;
        vec3 e = q - vec3(0.165 * side, 0.055, -0.335);
        float r = length(e.xy - vec2(u_head.w * 0.035, 0.004));
        c = mix(vec3(0.02, 0.012, 0.01), vec3(0.30, 0.15, 0.04), smoothstep(0.024, 0.030, r));
        c = mix(c, vec3(0.86, 0.82, 0.76), smoothstep(0.044, 0.049, r));
        glow = vec3(0.9) * smoothstep(0.014, 0.009, length(e.xy - vec2(u_head.w * 0.035 - 0.016, 0.022)));
        shine = 1.6;
    }
    else if (m < 5.5) { c = vec3(0.10, 0.018, 0.015); shine = 0.0; }
    else if (m < 6.5) { c = mix(vec3(0.10, 0.23, 0.17), vec3(0.30, 0.09, 0.06), grim) * (0.85 + 0.3 * value2(p.xy * 90.0)); fuzz = 0.2; }
    else if (m < 7.5) { c = vec3(0.78, 0.72, 0.60) * (0.9 + 0.2 * value2(p.xy * vec2(120.0, 40.0))); fuzz = 0.15; }
    else if (m < 8.5) { c = vec3(0.80, 0.55, 0.15); shine = 1.2; }
    else if (m < 9.5) { c = vec3(0.13, 0.06, 0.03); }
    else if (m < 10.5) { c = mix(vec3(0.20, 0.095, 0.040), vec3(0.42, 0.22, 0.10), grain3(vec2(p.x * 1.6, p.z * 16.0 + p.y * 16.0))); shine = 0.35; }
    else if (m < 11.5)
    {
        float plank = floor(p.x / 0.34);
        float edge = abs(fract(p.x / 0.34) - 0.5);
        c = mix(vec3(0.13, 0.065, 0.032), vec3(0.30, 0.16, 0.075), grain3(vec2(p.x * 14.0, p.y * 1.3 + plank * 5.0))) * (0.72 + 0.5 * hash1(vec2(plank, 3.0)));
        c *= 1.0 - 0.75 * smoothstep(0.475, 0.497, edge);
    }
    else if (m < 12.5)
    {
        float r = hash1(vec2(floor(p.x / 0.27), clamp(floor((p.y - 0.85) / 0.72), 0.0, 2.0)) + 0.5);
        c = r < 0.38 ? vec3(0.05, 0.20, 0.09) : (r < 0.70 ? vec3(0.36, 0.15, 0.03) : (r < 0.86 ? vec3(0.06, 0.13, 0.24) : vec3(0.30, 0.04, 0.05)));
        glow = c * (0.10 + 1.1 * pow(1.0 - abs(n.z), 2.0) * step(0.0, n.x)) * u_light.x;
        c *= 0.75;
        shine = 2.2;
    }
    else if (m < 13.5) { c = vec3(0.92, 0.80, 0.60); glow = vec3(0.75, 0.32, 0.08) * smoothstep(0.42, 0.72, p.y) * 0.55 * u_light.x; shine = 0.5; }
    else if (m < 14.5) { c = vec3(1.0, 0.7, 0.3); glow = vec3(2.6, 1.45, 0.50) * u_light.x * flicker(3.0); }
    else if (m < 15.5) { c = vec3(0.09, 0.085, 0.09); shine = 1.0; }
    else if (m < 16.5) { c = mix(vec3(0.62, 0.33, 0.11), vec3(0.86, 0.66, 0.38), smoothstep(0.55, 0.8, sin(p.x * 42.0 + p.z * 20.0) * n.y)); }
    else if (m < 17.5) { c = vec3(0.50, 0.24, 0.13) * (0.85 + 0.3 * value2(p.xy * 30.0)); shine = 0.5; }
    else if (m < 18.5)
    {
        // the night outside: a moon, stars, hills
        vec2 q = p.xy - vec2(1.95, 1.62);
        float moon = smoothstep(0.135, 0.125, length(q - vec2(0.17, 0.27)));
        float hill = smoothstep(0.012, 0.0, q.y + 0.27 - 0.07 * sin(q.x * 5.0 + 1.0) - 0.03 * sin(q.x * 13.0));
        glow = mix(vec3(0.05, 0.09, 0.22), vec3(0.11, 0.17, 0.33), q.y + 0.5) + vec3(1.0, 0.95, 0.80) * moon + vec3(0.25, 0.32, 0.5) * exp(-length(q - vec2(0.17, 0.27)) * 5.0);
        glow += step(0.993, hash1(floor(q * 55.0))) * 0.8;
        glow = mix(glow, vec3(0.018, 0.03, 0.065), hill) * (0.45 + 0.9 * u_light.y);
        // lights in the old mill
        glow += vec3(1.0, 0.55, 0.15) * (smoothstep(0.026, 0.010, length(q - vec2(-0.23, -0.225))) + 0.02 / (0.03 + length(q - vec2(-0.23, -0.225)) * 6.0)) * u_light.y * (0.6 + 0.4 * sin(u_view.y * 3.0));
        c = vec3(0.0);
        shine = 0.6;
    }
    else if (m < 20.5) { c = vec3(0.62, 0.17, 0.17); shine = 0.6; }
    else if (m > 22.5) { c = vec3(0.86, 0.60, 0.20); shine = 1.8; glow = vec3(0.10, 0.06, 0.01) * u_light.x; }
    else if (m < 21.5) { float r = hash1(vec2(floor(p.x / 0.27), 7.0)); c = mix(vec3(0.42, 0.10, 0.08), vec3(0.10, 0.17, 0.30), r); }
    else
    {
        c = mix(vec3(0.20, 0.10, 0.045), vec3(0.40, 0.22, 0.10), grain3(vec2(atan(p.z - 1.35, p.x + 2.05) * 9.0, p.y * 2.0)));
        float hoop = abs(abs(p.y - 0.30) - 0.42);
        if (hoop < 0.05) { c = vec3(0.10, 0.095, 0.10); shine = 0.9; }
    }
    c = c * c * 1.6 + c * 0.35;

    float ao = clamp(0.35 + 2.4 * map(p + n * 0.10) / 0.10 * 0.28 + 2.0 * map(p + n * 0.28) / 0.28 * 0.16, 0.0, 1.0);
    vec3 warm = mix(vec3(1.0, 0.56, 0.23), vec3(1.0, 0.20, 0.08), u_light.z) * u_light.x;
    vec3 cold = vec3(0.35, 0.52, 1.0) * u_light.y;
    vec3 a1 = vec3(-1.22, 0.80, -0.50);
    vec3 a2 = vec3(1.42, 0.74, -0.36);
    vec3 a3 = vec3(0.95, 2.42, 0.9);
    vec3 key = vec3(-1.5, 2.3, -2.6);
    vec3 b = p + n * 0.012;
    vec3 col = lamp(p, n, d, a1, warm * 1.15 * flicker(1.0), shine, 1.0);
    col += lamp(p, n, d, a2, warm * 0.85 * flicker(2.0), shine, 1.0);
    col += lamp(p, n, d, a3, warm * 1.35 * flicker(3.0), shine, 1.0);
    col += lamp(p, n, d, key, warm * vec3(1.0, 1.15, 1.35) * 6.0, shine, shadow(b, normalize(key - p), 3.2));
    col += lamp(p, n, d, vec3(2.0, 1.9, 0.9), cold * 2.6, shine, 1.0);
    col += (vec3(0.10, 0.055, 0.035) * u_light.x + vec3(0.02, 0.035, 0.09) * (0.4 + u_light.y)) * (0.6 + 0.4 * n.y);
    col = col * c * ao;
    // fur catches the light at its edge
    float rim = pow(clamp(1.0 + dot(n, d), 0.0, 1.0), 2.5);
    col += c * rim * fuzz * (warm * 1.2 + cold * 1.6) * (0.4 + 0.6 * n.y + 0.3);
    col += glow;
    col = mix(col, vec3(0.055, 0.030, 0.022) * u_light.x + vec3(0.010, 0.018, 0.04) * u_light.y, 1.0 - exp(-max(t - 4.6, 0.0) * 0.17));
    col += (flame(o, d, vec3(-1.22, 0.730, -0.42), t, 1.0) + flame(o, d, vec3(1.42, 0.610, -0.28), t, 2.0)) * (0.25 + 0.75 * u_light.x);
    vec3 ln = o + d * dot(a3 - o, d) - a3;
    col += warm * 0.030 / (0.05 + dot(ln, ln) * 2.5) * 0.35;
    // dust in the light
    vec2 dp = s * 9.0 + vec2(u_view.y * 0.10, u_view.y * 0.16);
    vec2 di = floor(dp);
    vec2 df = fract(dp) - 0.5 - 0.35 * vec2(hash1(di) - 0.5, hash1(di + 9.0) - 0.5);
    col += warm * step(0.86, hash1(di + 3.0)) * smoothstep(0.045, 0.0, length(df)) * 0.16 * (0.5 + 0.5 * sin(u_view.y + 40.0 * hash1(di)));
    col = col * (2.51 * col + 0.03) / (col * (2.43 * col + 0.59) + 0.14);
    col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));
    col *= 1.0 - 0.30 * dot(s / vec2(u_view.x, 1.0), s / vec2(u_view.x, 1.0)) * 0.7;
    col += (hash1(v_uv * 917.0 + fract(u_view.y)) - 0.5) / 128.0;
    gl_FragColor = vec4(col, 1.0);
}
