#version 450
// To rebuild SceneShaders.swift after editing:
//   cargo install naga-cli
//   naga --input-kind glsl --shader-stage frag -D FLIP=1 --metal-version 2.0 scenes.frag scenes.metal
// then change [[user(fake0)]] to [[buffer(0)]] and paste the result over the Metal code there (keep noctaScreen at the end).
//
// NOCTA scenes. One function per place; each returns linear light, which `main` turns into a photograph (exposure, film curve, grain).
layout(location = 0) out vec4 outColor;
layout(set = 0, binding = 0) uniform Scene {
    vec4 frame;   // width, height, time, beat
    vec4 pick;    // scene A, scene B, blend, energy
} u;

#define T u.frame.z
#define BEAT u.frame.w

float hash1(float n) { return fract(sin(n) * 43758.5453); }
float hash2(vec2 p) { vec3 q = fract(vec3(p.x, p.y, p.x) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec2 hash22(vec2 p) { return vec2(hash2(p), hash2(p + 57.31)); }
float hash3(vec3 p) { p = fract(p * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }

float noise2(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), f.x), mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), f.x), f.y);
}
float noise3(vec3 p) {
    vec3 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = mix(mix(hash3(i), hash3(i + vec3(1.0, 0.0, 0.0)), f.x), mix(hash3(i + vec3(0.0, 1.0, 0.0)), hash3(i + vec3(1.0, 1.0, 0.0)), f.x), f.y);
    float b = mix(mix(hash3(i + vec3(0.0, 0.0, 1.0)), hash3(i + vec3(1.0, 0.0, 1.0)), f.x), mix(hash3(i + vec3(0.0, 1.0, 1.0)), hash3(i + vec3(1.0, 1.0, 1.0)), f.x), f.y);
    return mix(a, b, f.z);
}
vec2 turn(vec2 p, float a) { float c = cos(a), s = sin(a); return vec2(c * p.x - s * p.y, s * p.x + c * p.y); }
float fbm2(vec2 p, int n) {
    float a = 0.5, s = 0.0;
    for (int i = 0; i < n; i++) { s += a * noise2(p); p = turn(p, 0.6) * 2.03 + 17.1; a *= 0.5; }
    return s;
}
float fbm3(vec3 p, int n) {
    float a = 0.5, s = 0.0;
    for (int i = 0; i < n; i++) { s += a * noise3(p); p = p * 2.02 + 11.3; a *= 0.5; }
    return s;
}
float sq(float x) { return x * x; }

// ---------------------------------------------------------------- sky

vec3 sunsetSky(vec3 rd, vec3 sun) {
    float y = max(rd.y, 0.0);
    float toward = max(dot(rd, sun), 0.0);
    vec3 high = vec3(0.045, 0.10, 0.24), mid = vec3(0.42, 0.24, 0.30), low = vec3(1.0, 0.42, 0.13);
    vec3 c = mix(low, mid, smoothstep(0.0, 0.17, y));
    c = mix(c, high, smoothstep(0.08, 0.55, y));
    c *= 0.45 + 0.75 * toward * toward;
    c += vec3(1.0, 0.45, 0.15) * pow(toward, 8.0) * 0.55;
    c += vec3(1.0, 0.62, 0.30) * pow(toward, 90.0) * 1.3;
    c += vec3(1.0, 0.85, 0.6) * smoothstep(0.99955, 0.9998, dot(rd, sun)) * 14.0;
    return c;
}

vec3 cloudLayer(vec3 base, vec3 rd, vec3 sun, float cover, vec3 lit, vec3 shade) {
    if (rd.y < 0.015) return base;
    vec2 p = rd.xz / (rd.y + 0.07) * 0.75 + vec2(T * 0.008, T * 0.004);
    float d = fbm2(p + 0.5 * fbm2(p * 1.6, 3), 6);
    float a = smoothstep(cover, cover + 0.32, d);
    float ahead = fbm2(p + sun.xz * 0.16 + 0.5 * fbm2((p + sun.xz * 0.16) * 1.6, 3), 4);
    float light = clamp((d - ahead) * 3.2 + 0.42, 0.0, 1.0);
    float edge = a * (1.0 - a) * 4.0;
    float toward = pow(max(dot(rd, sun), 0.0), 6.0);
    vec3 c = mix(shade, lit, light) + lit * edge * toward * 1.6;
    return mix(base, c, a * smoothstep(0.015, 0.16, rd.y) * 0.95);
}

// ---------------------------------------------------------------- water

// Sum of sharpened waves; each one drags the next along, which is what gives water its pinched crests.
float seaHeight(vec2 p, int n, float rough) {
    float angle = 0.0, freq = 1.0, speed = 1.6, weight = 1.0, total = 0.0, sum = 0.0;
    for (int i = 0; i < n; i++) {
        vec2 d = vec2(sin(angle), cos(angle));
        float x = dot(d, p) * freq + T * speed;
        float w = exp(sin(x) - 1.0);
        p -= d * w * cos(x) * weight * 0.38;
        total += w * weight;
        sum += weight;
        weight = mix(weight, 0.0, rough);
        freq *= 1.18;
        speed *= 1.07;
        angle += 1232.399963;
    }
    return total / sum;
}

vec3 sea(vec2 uv, float stormy) {
    vec3 ro = vec3(T * 0.25, mix(1.55, 2.1, stormy) + 0.12 * sin(T * 0.5), T * 0.12);
    float roll = sin(T * 0.37) * mix(0.012, 0.035, stormy);
    uv = turn(uv, roll);
    vec3 rd = normalize(vec3(uv.x, uv.y - 0.02 + 0.015 * sin(T * 0.43), 1.45));
    vec3 sun = normalize(vec3(0.16, 0.085, 1.0));
    float flash = stormy * pow(max(0.0, noise2(vec2(floor(T * 11.0) * 0.37, floor(T * 0.27))) - 0.62) * 2.6, 2.0) * step(0.66, hash1(floor(T * 0.27)));

    vec3 sky;
    if (stormy > 0.5) {
        vec3 base = mix(vec3(0.075, 0.09, 0.105), vec3(0.018, 0.022, 0.03), smoothstep(0.0, 0.5, max(rd.y, 0.0)));
        sky = cloudLayer(base, rd, normalize(vec3(-0.3, 0.6, 1.0)), 0.22, vec3(0.12, 0.135, 0.15), vec3(0.018, 0.021, 0.028));
        sky += vec3(0.55, 0.65, 0.95) * flash * (0.35 + 0.9 * fbm2(rd.xz / (max(rd.y, 0.0) + 0.1) * 1.4, 4));
        // The bolt itself.
        float bx = (hash1(floor(T * 0.27) + 3.0) - 0.5) * 1.5;
        float path = bx + (fbm2(vec2(uv.y * 5.0, floor(T * 0.27) * 7.0), 5) - 0.5) * 0.5;
        float bolt = 0.0016 / (abs(uv.x - path) + 0.0008) * smoothstep(-0.02, 0.05, uv.y);
        sky += vec3(0.7, 0.8, 1.0) * bolt * flash * 3.0;
    } else {
        sky = cloudLayer(sunsetSky(rd, sun), rd, sun, 0.40, vec3(1.15, 0.55, 0.30), vec3(0.13, 0.10, 0.17));
    }
    vec3 color = sky;
    if (rd.y < 0.012) {
        float depth = mix(0.62, 1.25, stormy), rough = mix(0.20, 0.17, stormy);
        float far = ro.y / max(0.0008, -rd.y);
        float t = max(0.0, (ro.y - depth) / max(0.0008, -rd.y));
        for (int i = 0; i < 34; i++) {
            vec3 p = ro + rd * t;
            float h = seaHeight(p.xz * mix(1.0, 0.62, stormy), 11, rough) * depth;
            float gap = p.y - h;
            if (gap < 0.004 * t || t > 220.0) break;
            t += gap * 0.75;
        }
        t = min(t, 240.0);
        vec3 p = ro + rd * t;
        float s = mix(1.0, 0.62, stormy);
        float e = 0.006 + 0.0022 * t;
        int detail = t < 14.0 ? 26 : 17;
        float h0 = seaHeight(p.xz * s, detail, rough) * depth;
        float hx = seaHeight((p.xz + vec2(e, 0.0)) * s, detail, rough) * depth;
        float hz = seaHeight((p.xz + vec2(0.0, e)) * s, detail, rough) * depth;
        vec3 n = normalize(vec3(h0 - hx, e, h0 - hz));
        n = normalize(mix(n, vec3(0.0, 1.0, 0.0), 0.75 * smoothstep(8.0, 160.0, t)));
        vec3 r = reflect(rd, n);
        r.y = abs(r.y);
        float fresnel = 0.02 + 0.98 * pow(1.0 - max(0.0, dot(n, -rd)), 5.0);
        vec3 mirrored, body;
        if (stormy > 0.5) {
            mirrored = mix(vec3(0.085, 0.10, 0.115), vec3(0.03, 0.036, 0.045), smoothstep(0.0, 0.5, r.y)) + vec3(0.4, 0.5, 0.75) * flash * 0.5;
            body = vec3(0.006, 0.016, 0.02) + vec3(0.015, 0.045, 0.045) * h0;
        } else {
            mirrored = sunsetSky(r, sun);
            float through = pow(max(0.0, dot(rd, normalize(sun + n * 0.25))), 3.0) * max(0.0, h0 - 0.12);
            body = vec3(0.004, 0.017, 0.028) + vec3(0.02, 0.16, 0.13) * through * 1.1;
            mirrored += vec3(1.0, 0.62, 0.32) * pow(max(0.0, dot(r, sun)), 420.0) * 7.0;
        }
        color = mix(body, mirrored, fresnel);
        // Foam where the crests pinch.
        float crest = smoothstep(mix(0.50, 0.46, stormy), mix(0.72, 0.70, stormy), h0 / depth);
        float lace = smoothstep(0.42, 0.75, fbm2(p.xz * 5.0 + T * 0.15, 5)) * (1.0 - smoothstep(6.0, 60.0, t));
        color = mix(color, stormy > 0.5 ? vec3(0.20, 0.23, 0.25) * (1.0 + 3.0 * flash) : vec3(0.75, 0.48, 0.36) * 0.7, crest * lace * mix(0.45, 0.85, stormy));
        color = mix(color, sky, smoothstep(30.0, 230.0, t));
    }
    if (stormy > 0.5) {
        for (int k = 0; k < 3; k++) {
            float z = 1.0 + float(k) * 0.8;
            vec2 q = turn(uv, 0.16) * vec2(46.0, 3.0) * z + vec2(0.0, T * (13.0 - float(k) * 2.0));
            vec2 id = floor(q);
            float drop = step(0.72, hash2(id + float(k) * 19.0)) * smoothstep(0.32, 0.0, abs(fract(q.x) - 0.5)) * smoothstep(0.0, 0.4, fract(q.y)) * smoothstep(1.0, 0.6, fract(q.y));
            color += vec3(0.32, 0.38, 0.45) * drop * 0.06 / z * (1.0 + 4.0 * flash);
        }
    }
    return color;
}

// ---------------------------------------------------------------- above the clouds at sunset

float cloudDensity(vec3 p, int n) {
    p.z += T * 0.35;
    float shape = fbm3(p * vec3(0.62, 0.95, 0.62), n);
    float floorH = smoothstep(1.15, -0.9, p.y);
    return clamp((shape - 0.655 + 0.34 * floorH) * 4.6, 0.0, 1.0);
}

vec3 sunrise(vec2 uv) {
    vec3 ro = vec3(0.0, 1.75, 0.0);
    vec3 rd = normalize(vec3(uv.x, uv.y - 0.10, 1.35));
    vec3 sun = normalize(vec3(-0.18, 0.115, 1.0));
    vec3 sky = cloudLayer(sunsetSky(rd, sun), rd, sun, 0.48, vec3(0.95, 0.40, 0.22), vec3(0.11, 0.075, 0.14));
    vec3 light = vec3(0.0);
    float clear = 1.0;
    float toward = pow(max(0.0, dot(rd, sun)), 5.0);
    float t = 0.4 + 0.22 * hash2(gl_FragCoord.xy + fract(T) * 61.0);
    if (rd.y < 0.16) {
        for (int i = 0; i < 52; i++) {
            vec3 p = ro + rd * t;
            if (p.y < -2.2 || clear < 0.03 || t > 34.0) break;
            if (p.y < 1.3) {
                float d = cloudDensity(p, 5);
                if (d > 0.01) {
                    float shadow = cloudDensity(p + sun * 0.75, 3) * 0.9 + cloudDensity(p + sun * 1.9, 3) * 0.6;
                    float lit = exp(-shadow * 2.6);
                    vec3 c = mix(vec3(0.060, 0.050, 0.110), vec3(1.05, 0.46, 0.22) * (0.42 + 1.1 * toward), lit);
                    c = mix(c, sunsetSky(normalize(vec3(rd.x, 0.02, rd.z)), sun) * 0.62, smoothstep(9.0, 34.0, t));
                    float a = (1.0 - exp(-d * (0.35 + t * 0.09) * 2.4)) * smoothstep(1.3, 0.9, p.y) * (1.0 - smoothstep(18.0, 33.0, t));
                    light += clear * a * c;
                    clear *= 1.0 - a;
                }
            }
            t += (0.15 + t * 0.040) * (0.86 + 0.28 * hash2(gl_FragCoord.xy + float(i) * 7.0));
        }
    }
    vec3 color = light + sky * clear;
    return color + vec3(1.0, 0.5, 0.2) * pow(max(0.0, dot(rd, sun)), 30.0) * 0.35;
}

// ---------------------------------------------------------------- fire

float tongues(vec2 p, float seed, float speed) {
    // Rising noise, pushed sideways by slower noise: hot gas curling as it climbs.
    vec2 q = vec2(p.x, p.y - T * speed);
    vec2 w = vec2(fbm2(q * vec2(1.5, 0.9) + seed, 4), fbm2(q * vec2(1.5, 0.9) + seed + 7.7, 4)) - 0.47;
    float lift = smoothstep(0.0, 0.8, p.y);
    vec2 z = vec2(p.x + w.x * (0.35 + 0.95 * lift), q.y + w.y * 0.55);
    float n = fbm2(z * vec2(2.9, 1.15) + seed * 3.0, 6);
    float strands = 1.0 - abs(2.0 * fbm2(z * vec2(4.6, 1.3) + seed * 5.0 + 3.0, 5) - 1.0);
    return n * 0.70 + strands * 0.42;
}

vec3 fire(vec2 uv) {
    vec2 p = vec2(uv.x, uv.y + 0.52);
    vec3 sum = vec3(0.0);
    for (int i = 0; i < 4; i++) {
        float f = float(i);
        float z = 1.55 - f * 0.23;                             // back to front
        vec2 q = vec2(p.x * z + (f - 1.5) * 0.17, p.y * z);
        float n = tongues(q, f * 4.3 + 1.0, 0.85 + 0.16 * f);
        float wide = 0.62 + 0.13 * f;
        float bed = exp(-pow(abs(q.x) / wide, 3.2));
        float body = n * 1.55 + bed * 0.62 - 0.98 - q.y * (0.92 + 0.10 * f) - (1.0 - bed) * 0.35;
        body -= 0.16 + 0.30 * smoothstep(0.62, 0.30, n);
        float heat = clamp(body * 1.35, 0.0, 1.35);
        float glowEdge = smoothstep(0.0, 0.22, heat);
        vec3 tone = vec3(1.0, 0.115, 0.008) * smoothstep(0.0, 0.35, heat)
                  + vec3(0.45, 0.30, 0.020) * smoothstep(0.20, 1.0, heat)
                  + vec3(0.30, 0.42, 0.20) * smoothstep(0.85, 1.35, heat);
        sum = sum * (1.0 - 0.45 * glowEdge) + tone * (0.42 + 0.85 * heat) * (0.55 + 0.15 * f);
    }
    sum *= 0.90;
    vec3 color = sum * (0.95 + 0.22 * BEAT);
    // Smoke catching the light, and the glow on the air.
    float smoke = fbm2(uv * vec2(1.6, 1.1) + vec2(0.0, -T * 0.22), 5);
    color += vec3(0.13, 0.034, 0.010) * smoke * smoothstep(0.8, -0.6, uv.y) * exp(-abs(uv.x) * 0.9);
    // Sparks, riding the same draught.
    for (int layer = 0; layer < 3; layer++) {
        float s = 5.0 + float(layer) * 4.0;
        vec2 q = uv * s;
        q.y -= T * (2.1 + float(layer) * 0.6);
        q.x += sin(q.y * 0.55 + float(layer) * 2.0 + T * 0.6) * 0.6;
        vec2 id = floor(q);
        vec2 at = hash22(id + float(layer) * 31.0);
        float on = step(0.90, hash2(id * 1.7 + 4.0));
        vec2 off = fract(q) - 0.2 - 0.6 * at;
        off.y *= 0.55;
        float spark = on * exp(-dot(off, off) * 1700.0 / (1.0 + float(layer))) * (0.5 + 0.5 * sin(T * 17.0 + at.x * 50.0));
        color += vec3(1.0, 0.45, 0.12) * spark * 3.2 * smoothstep(0.75, -0.3, uv.y) * smoothstep(1.3, 0.3, abs(uv.x));
    }
    return color;
}

// ---------------------------------------------------------------- night sky over mountains and a lake

vec3 stars(vec2 p) {
    vec3 c = vec3(0.0);
    for (int k = 0; k < 3; k++) {
        float s = 38.0 + float(k) * 46.0;
        vec2 q = p * s, id = floor(q);
        vec2 at = hash22(id + float(k) * 91.0);
        float m = hash2(id * 1.31 + 7.0);
        float bright = pow(m, 34.0 - float(k) * 7.0) * 1.5;
        float twinkle = 0.75 + 0.25 * sin(T * (1.5 + 4.0 * at.x) + at.y * 60.0);
        float d = length(fract(q) - 0.15 - 0.7 * at);
        vec3 hue = mix(vec3(1.0, 0.78, 0.6), vec3(0.65, 0.8, 1.0), at.y);
        c += hue * bright * twinkle * (exp(-d * d * 420.0) * 2.6 + exp(-d * 16.0) * 0.12);
    }
    return c;
}

vec3 nightSky(vec2 uv) {
    vec3 c = mix(vec3(0.030, 0.045, 0.085), vec3(0.004, 0.007, 0.020), smoothstep(-0.05, 0.55, uv.y));
    vec2 g = turn(uv + vec2(0.1, -0.25), -0.62);
    g.x += T * 0.0016;
    float band = exp(-sq(g.y * 4.4 + 0.35 * (fbm2(g * 2.2, 3) - 0.5)));
    float dust = fbm2(g * vec2(3.2, 5.0) + 3.0, 6);
    float lanes = smoothstep(0.42, 0.68, fbm2(g * vec2(4.0, 9.0) + 21.0, 5));
    float grainy = 0.55 + 0.9 * noise2(g * 160.0) * noise2(g * 90.0 + 5.0);
    c += band * (vec3(0.050, 0.052, 0.080) * dust * dust * 1.7 + vec3(0.075, 0.045, 0.035) * dust * dust * dust * 2.4) * grainy * (1.0 - 0.9 * lanes);
    c += stars(uv + T * 0.0012) * (0.5 + 1.1 * band) * (1.0 - 0.6 * lanes * band);
    // The moon.
    vec2 m = (uv - vec2(0.52, 0.30)) / 0.062;
    float r = length(m);
    if (r < 1.0) {
        vec3 n = vec3(m, sqrt(1.0 - r * r));
        float maria = fbm2(m * 1.7 + 4.0, 5);
        float pits = 0.0;
        for (int k = 0; k < 3; k++) {
            float s = 3.0 + float(k) * 3.4;
            vec2 q = m * s + float(k) * 7.0, id = floor(q);
            float d = length(fract(q) - 0.3 - 0.4 * hash22(id));
            float rad = 0.12 + 0.2 * hash2(id + 3.0);
            pits += (smoothstep(rad, rad * 0.5, d) * -0.045 + smoothstep(0.09, 0.0, abs(d - rad)) * 0.045);
        }
        float light = max(0.0, dot(n, normalize(vec3(-0.55, 0.25, 0.75))));
        c = vec3(1.0, 0.96, 0.88) * (0.62 - 0.42 * smoothstep(0.38, 0.62, maria) + pits) * pow(light, 0.7) * 2.3;
    }
    c += vec3(0.32, 0.38, 0.52) * (exp(-max(0.0, r - 1.0) * 0.8) * 0.22 + exp(-max(0.0, r - 1.0) * 0.16) * 0.07);
    return c;
}

float ridge(float x, float seed) {
    float h = 0.0, a = 0.5;
    float p = x + seed * 13.7;
    for (int i = 0; i < 7; i++) { h += a * (1.0 - abs(2.0 * noise2(vec2(p, seed * 3.1)) - 1.0)); p = p * 2.07 + 5.3; a *= 0.46; }
    return h;
}

vec3 nightLand(vec2 uv) {
    vec3 c = nightSky(uv);
    vec3 air = vec3(0.045, 0.062, 0.105);
    for (int k = 0; k < 4; k++) {
        float f = float(k);
        float base = -0.045 - f * 0.028;
        float h = base + (0.30 - f * 0.055) * (ridge(uv.x * (0.85 + f * 0.5) + f * 3.0, f + 1.0) - 0.46);
        float a = smoothstep(-0.0015, 0.0015, h - uv.y);
        float deep = h - uv.y;
        // Moonlight raking across the faces of the nearer slopes.
        float g = fbm2(vec2(uv.x * 9.0 + f * 5.0, uv.y * 15.0), 5);
        float face = smoothstep(0.45, 0.75, g) * smoothstep(0.13, 0.0, deep);
        vec3 rock = mix(air, vec3(0.006, 0.009, 0.016), 0.30 + f * 0.21) + vec3(0.10, 0.12, 0.17) * face * (0.42 - 0.09 * f);
        rock += air * 0.55 * smoothstep(0.03, 0.17, deep) * (1.0 - f * 0.2);
        c = mix(c, rock, a);
    }
    return c;
}

vec3 night(vec2 uv) {
    float shore = -0.20;
    if (uv.y > shore) return nightLand(uv);
    float d = shore - uv.y;
    float far = 0.045 / (d + 0.02);
    vec2 w = vec2(uv.x * far * 9.0, far * 26.0);
    float ripple = noise2(w * vec2(2.0, 1.2) + vec2(T * 0.3, T * 0.9)) + 0.5 * noise2(w * vec2(5.0, 2.3) - vec2(T * 0.2, T * 1.3)) - 0.75;
    vec2 m = vec2(uv.x + ripple * d * 0.10, 2.0 * shore - uv.y + ripple * d * 0.42 + 0.004);
    vec3 c = nightLand(m) * mix(0.72, 0.34, smoothstep(0.0, 0.32, d));
    c += vec3(0.5, 0.56, 0.68) * exp(-sq((uv.x - 0.52) * 7.0)) * smoothstep(0.25, 0.7, ripple + 0.35) * 0.22;
    c += vec3(0.05, 0.065, 0.10) * smoothstep(0.03, 0.0, d);
    return c;
}

// ---------------------------------------------------------------- city lights, out of focus

float disc(vec2 p, float r) { float d = length(p); return smoothstep(r, r * 0.86, d) * (0.72 + 0.5 * smoothstep(r * 0.55, r, d)); }

vec3 lampHue(float h) {
    if (h < 0.42) return vec3(1.0, 0.55, 0.20);
    if (h < 0.62) return vec3(1.0, 0.82, 0.58);
    if (h < 0.76) return vec3(1.0, 0.16, 0.12);
    if (h < 0.86) return vec3(0.25, 0.75, 1.0);
    if (h < 0.93) return vec3(0.95, 0.25, 0.75);
    return vec3(0.25, 1.0, 0.55);
}

vec3 bokeh(vec2 uv, float size) {
    vec3 c = mix(vec3(0.010, 0.014, 0.026), vec3(0.040, 0.026, 0.024), smoothstep(0.45, -0.35, uv.y));
    for (int k = 0; k < 3; k++) {
        float s = 3.0 + float(k) * 1.7;
        vec2 slide = vec2(float(k) * 5.3 + T * 0.010 * (1.0 + float(k)), float(k) * 2.7);
        vec2 id = floor(uv * s + slide);
        for (int j = 0; j < 9; j++) {
            vec2 cell = id + vec2(float(j % 3) - 1.0, float(j / 3) - 1.0);
            vec2 h = hash22(cell + float(k) * 17.0);
            float on = step(0.60, hash2(cell * 1.9 + float(k)));
            vec2 at = (cell + 0.15 + 0.7 * h - slide) / s;
            float height = exp(-sq((at.y + 0.10) * 3.6));
            float glimmer = 0.8 + 0.2 * sin(T * (0.6 + 2.0 * h.x) + h.y * 40.0);
            vec3 hue = lampHue(hash2(cell + 5.0));
            c += hue * hue * disc(uv - at, size * (0.55 + 0.75 * h.y)) * on * height * glimmer * (0.10 + 0.55 * h.x * h.x);
        }
    }
    return c;
}

// ---------------------------------------------------------------- rain on a window

// Returns how far the glass bends the view (xy) and how wiped-clear it is (z).
vec3 glass(vec2 uv, float s, float seed) {
    vec2 grid = vec2(s * 1.5, s * 0.62);
    vec2 q = uv * grid;
    float col = floor(q.x);
    q.y += T * (0.05 + 0.09 * hash1(col + seed)) + hash1(col * 3.7 + seed) * 10.0;
    vec2 id = vec2(col, floor(q.y));
    vec2 f = fract(q);
    float h = hash2(id + seed);
    float on = step(0.45, h);
    // Drops hold, then let go: a stick-slip fall.
    float life = fract(T * (0.07 + 0.06 * h) + h * 7.0);
    float y = 0.84 - 0.70 * smoothstep(0.50, 1.0, life) - 0.03 * sin(life * 11.0);
    float x = 0.5 + (h - 0.72) * 0.9 + sin(uv.y * 21.0 + h * 40.0) * 0.05 + sin(uv.y * 57.0 + h * 9.0) * 0.018;
    vec2 d = (f - vec2(x, y)) / grid;                       // now in screen units
    float size = (0.0085 + 0.0075 * hash2(id + 4.0)) * 7.0 / s;
    vec2 e = d / size;
    e.y *= e.y > 0.0 ? 0.62 : 1.0;                          // heavier at the bottom
    e.x *= 1.0 + 0.10 * sin(e.y * 3.0 + h * 9.0);
    float drop = smoothstep(1.0, 0.80, length(e));
    float below = smoothstep(0.0, size, d.y) * smoothstep(0.30, 0.02, d.y) * step(f.y, 0.985);
    float trail = smoothstep(size * 0.62, size * 0.35, abs(d.x)) * below;
    // Beads left behind in the trail.
    float step_ = size * 2.7;
    float cellY = floor(uv.y / step_);
    vec2 b = vec2(d.x + (hash1(cellY + h * 50.0) - 0.5) * size * 0.6, (fract(uv.y / step_) - 0.5) * step_) / (size * (0.22 + 0.32 * hash1(cellY * 1.3 + h)));
    float bead = smoothstep(1.0, 0.72, length(b)) * below;
    vec2 bend = (e * drop + b * bead * (1.0 - drop)) * on;
    return vec3(bend, max(drop, max(trail * 0.75, bead)) * on);
}

vec3 mist(vec2 uv, float s) {
    vec2 q = uv * s, id = floor(q);
    vec2 h = hash22(id);
    float life = fract(T * 0.03 + h.x * 9.0);
    float r = (0.07 + 0.19 * h.y * h.y) * smoothstep(0.0, 0.15, life) * smoothstep(1.0, 0.8, life);
    vec2 d = (fract(q) - 0.28 - 0.44 * h) / max(0.001, r);
    d.x *= 1.0 + 0.22 * sin(d.y * 2.0 + h.x * 20.0);
    float a = smoothstep(1.0, 0.75, length(d)) * step(0.40, hash2(id + 8.0));
    return vec3(d * a, a);
}

vec3 rain(vec2 uv) {
    vec3 a = glass(uv, 4.6, 1.0), b = glass(uv + vec2(0.37, 0.11), 7.5, 5.0), m = mist(uv, 21.0), m2 = mist(uv + 0.31, 39.0), m3 = mist(uv + 0.77, 66.0);
    vec3 g = a;
    if (b.z > g.z) g = b;
    if (m.z > g.z) g = m;
    if (m2.z > g.z) g = m2;
    if (m3.z > g.z) g = m3;
    vec3 fog = bokeh(uv, 0.092) * 0.80 + vec3(0.020, 0.021, 0.027) * (0.6 + 0.8 * fbm2(uv * 2.0 + 3.0, 4));
    // Each drop is a tiny lens: it shows the whole street, sharp and upside down.
    vec3 seen = bokeh(uv * 0.35 - g.xy * vec2(0.34, 0.30), 0.040) * 1.9 + vec3(0.012, 0.014, 0.020);
    float r = length(g.xy);
    seen *= 1.0 - 0.80 * smoothstep(0.55, 1.0, r);
    vec3 c = mix(fog, seen, g.z * 0.95);
    c += vec3(0.80, 0.88, 1.0) * smoothstep(0.30, 0.05, length(g.xy - vec2(-0.38, 0.44))) * g.z * 0.42 * step(0.02, r);
    c += vec3(0.20, 0.17, 0.15) * smoothstep(0.55, 0.95, r) * smoothstep(0.0, -0.9, g.y) * g.z * 0.35;
    float far = noise2(vec2(uv.x * 190.0 + uv.y * 16.0, uv.y * 4.0 + T * 14.0));
    c += vec3(0.07, 0.08, 0.10) * smoothstep(0.84, 1.0, far) * 0.22;
    return c;
}

// ---------------------------------------------------------------- driving through a wet city at night

vec3 cityAhead(vec2 uv, float smear) {
    // Haze of light over the horizon, then two rows of towers with lit windows.
    vec3 c = mix(vec3(0.115, 0.070, 0.055), vec3(0.012, 0.015, 0.032), smoothstep(-0.02, 0.42, uv.y));
    for (int k = 0; k < 3; k++) {
        float f = float(k);
        float s = 7.5 - f * 2.0;
        float x = uv.x * s + f * 9.0;
        float id = floor(x), fx = fract(x);
        float open = smoothstep(0.05 + 0.10 * f, 0.32 + 0.22 * f, abs((id + 0.5 - f * 9.0) / s));
        float tall = (0.07 + 0.25 * hash1(id * 1.3 + f * 7.0)) * (0.55 + 0.45 * f) * mix(0.45, 1.25, open);
        float a = step(uv.y, tall) * step(0.03, fx);
        vec3 wall = mix(vec3(0.050, 0.036, 0.040), vec3(0.008, 0.009, 0.015), 0.35 + 0.3 * f);
        float fine = 15.0 + floor(hash1(id + 2.0) * 8.0);
        vec2 win = vec2(fx * fine, uv.y * s * 24.0);
        vec2 wid = floor(win) + id * 31.0 + f * 77.0;
        vec2 wf = abs(fract(win) - 0.5);
        float pane = smoothstep(0.46, 0.14, wf.x) * smoothstep(0.42, 0.12, wf.y);
        float lively = hash1(id * 4.1 + f);
        float on = step(0.90 - 0.42 * lively * hash1(floor(win.y) * 0.7 + id), hash2(wid)) * step(0.012, uv.y);
        vec3 glow = mix(vec3(1.0, 0.62, 0.28), vec3(0.70, 0.85, 1.0), step(0.78, hash2(wid + 3.0)));
        c = mix(c, wall + glow * glow * pane * on * (0.08 + 0.55 * sq(hash2(wid + 9.0))), a);
        c = mix(c, vec3(0.060, 0.038, 0.034), (0.52 - 0.17 * f) * a * smoothstep(0.30, -0.02, uv.y));
        c += vec3(0.05, 0.028, 0.02) * exp(-abs(uv.y) * 9.0) * (0.5 - 0.12 * f);
    }
    float zoom = T * 0.42;
    for (int i = 0; i < 9; i++) {
        float f = float(i);
        float z = 1.0 - fract(zoom * 0.55 + f / 9.0);                  // 1 far away, 0 beside us
        float near = 1.0 / (0.06 + z * 3.2);
        float fade = smoothstep(1.0, 0.80, z) * smoothstep(0.0, 0.05, z);
        for (int side = 0; side < 2; side++) {
            float sg = float(side) * 2.0 - 1.0;
            // Street lamps.
            vec2 lamp = vec2(sg * 0.34, 0.135) * near;
            float r = 0.0085 * near;
            vec2 d = (uv - lamp) * vec2(1.0, smear);
            c += vec3(1.0, 0.56, 0.22) * (disc(d, r) * 1.1 + exp(-length(d) / (r * 2.6)) * 0.30) * fade;
            float post = smoothstep(0.0016 * near, 0.0004 * near, abs(uv.x - sg * 0.375 * near)) * step(uv.y, lamp.y + 0.01 * near) * step(-0.08 * near, uv.y);
            c = mix(c, vec3(0.012, 0.011, 0.014), post * fade * 0.8);
        }
    }
    for (int i = 0; i < 6; i++) {
        float f = float(i);
        float h = hash1(f * 5.1 + 2.0);
        // Oncoming headlights on the left, tail lights ahead on the right.
        float z = 1.0 - fract(zoom * (0.75 + 0.2 * h) + h * 3.0);
        float near = 1.0 / (0.07 + z * 3.0);
        float fade = smoothstep(1.0, 0.75, z) * smoothstep(0.0, 0.08, z);
        float z2 = 0.32 + 0.30 * h + 0.07 * sin(T * 0.23 + f * 2.0);
        float near2 = 1.0 / (0.07 + z2 * 3.0);
        for (int w = 0; w < 2; w++) {
            float o = (float(w) - 0.5) * 0.052;
            vec2 d = (uv - vec2(-0.125 - 0.05 * mod(f, 2.0) + o, -0.040) * near) * vec2(1.0, smear);
            float r = 0.0075 * near;
            c += vec3(0.95, 0.97, 1.0) * (disc(d, r) * 1.6 + exp(-length(d) / (r * 2.6)) * 0.20) * fade;
            vec2 e = (uv - vec2(0.075 + 0.10 * mod(f, 2.0) + o * 0.8, -0.038) * near2) * vec2(1.0, smear);
            float r2 = 0.0056 * near2;
            c += vec3(1.0, 0.06, 0.04) * (disc(e, r2) * 1.1 + exp(-length(e) / (r2 * 2.6)) * 0.30);
        }
    }
    return c;
}

vec3 city(vec2 uv) {
    uv.y += 0.02 + 0.0025 * sin(T * 5.1) * noise2(vec2(T * 2.0, 1.0));
    float horizon = -0.045;
    vec2 p = uv - vec2(0.0, horizon);
    if (p.y > 0.0) return cityAhead(p + vec2(0.0, 0.0), 1.0);
    float d = -p.y;
    float z = 0.16 / (d + 0.004);
    vec2 road = vec2(p.x * z * 6.0, z * 3.0 + T * 5.2);
    float grain = fbm2(road * vec2(2.2, 1.1), 4);
    float wet = smoothstep(0.32, 0.62, fbm2(road * vec2(0.55, 0.22) + 9.0, 4));
    // Rough asphalt drags the reflections out into long streaks.
    float jitter = (noise2(vec2(p.x * 190.0, road.y * 2.0)) - 0.5) * (0.012 + 0.05 * (1.0 - wet)) * (0.4 + d * 3.0);
    vec3 mirror = vec3(0.0);
    for (int i = 0; i < 4; i++) {
        float k = (float(i) + 0.5) / 4.0;
        mirror += cityAhead(vec2(p.x + jitter * (0.5 + k), d * (0.62 + 0.75 * k) + (grain - 0.45) * 0.04), 0.30);
    }
    mirror *= 0.25;
    vec3 c = vec3(0.012, 0.011, 0.013) * (0.6 + grain) + mirror * mix(0.26, 0.80, wet) * (0.55 + 0.6 * exp(-d * 5.0));
    float lane = abs(p.x * z * 6.0);
    float dash = step(0.62, fract(road.y * 0.30)) * smoothstep(0.045, 0.028, abs(lane - 0.62)) * smoothstep(7.0, 1.5, z);
    c += vec3(0.42, 0.38, 0.32) * dash * 0.16 * smoothstep(0.25, 0.6, grain);
    return c;
}

// ---------------------------------------------------------------- candlelight

vec3 candle(vec2 uv, vec2 at, float size, float seed, vec3 back) {
    vec2 p = (uv - at) / size;
    float sway = (noise2(vec2(T * 1.1 + seed * 9.0, seed)) - 0.5) * 0.24;
    float flick = 0.86 + 0.14 * noise2(vec2(T * 7.0 + seed * 5.0, 2.0));
    vec3 c = back;
    // Wax, lit from inside near the top.
    float rim = 0.02 * sin(p.x * 9.0 + seed * 4.0);
    float bodyA = smoothstep(0.302, 0.29, abs(p.x)) * smoothstep(0.012, -0.012, p.y + 0.42 + rim);
    float round_ = sqrt(max(0.0, 1.0 - sq(p.x / 0.31)));
    float under = max(0.0, -(p.y + 0.42));
    vec3 wax = vec3(0.62, 0.40, 0.26) * (0.10 + 0.32 * round_) * exp(-under * 0.42) + vec3(1.0, 0.42, 0.12) * exp(-under * 2.6) * (0.55 + 0.5 * round_) * flick;
    c = mix(c, wax, bodyA);
    float wick = smoothstep(0.018, 0.008, abs(p.x - sway * 0.12 * (p.y + 0.42))) * step(-0.42, p.y) * step(p.y, -0.16);
    c = mix(c, vec3(0.03, 0.015, 0.01), wick);
    // The flame: a teardrop, blue at the root, white-gold in the middle.
    float y = (p.y + 0.27) / 0.92;
    float bendx = p.x - sway * y * y * 0.9;
    float w = 0.17 * pow(clamp(y, 0.0, 1.0), 0.42) * pow(clamp(1.0 - y, 0.0, 1.0), 0.78) * 1.9;
    float f = smoothstep(1.0, 0.25, abs(bendx) / max(0.001, w)) * step(0.0, y) * step(y, 1.0);
    vec3 hot = mix(vec3(1.0, 0.50, 0.12), vec3(1.0, 0.86, 0.55), smoothstep(0.1, 0.75, f)) * mix(1.0, 0.7, smoothstep(0.55, 1.0, y));
    hot = mix(vec3(0.10, 0.18, 0.75) * 0.6, hot, smoothstep(0.03, 0.26, y));
    hot *= 1.0 - 0.5 * exp(-sq((y - 0.16) * 9.0)) * smoothstep(0.4, 1.0, f);
    c = mix(c, hot * 2.6 * flick, f);
    float r = length(p * vec2(1.0, 0.8) - vec2(0.0, 0.08));
    return c + vec3(1.0, 0.45, 0.14) * (exp(-r * 2.4) * 0.38 + exp(-r * 0.75) * 0.085) * flick * (1.0 + 0.2 * BEAT);
}

vec3 petals(vec2 uv, vec3 back) {
    vec3 c = back;
    for (int i = 0; i < 16; i++) {
        float f = float(i);
        float h = hash1(f * 3.3 + 1.0), h2 = hash1(f * 7.9 + 2.0);
        float z = 0.55 + 1.7 * h * h;
        float cyc = T * (0.055 + 0.030 * h2) * sqrt(z) + h2 * 5.0;
        float turnNo = floor(cyc);
        float along = fract(cyc);
        vec2 at = vec2((hash1(f + turnNo * 1.7) - 0.5) * 2.3 + 0.13 * sin(T * 0.8 + f), 0.72 - 1.45 * along);
        vec2 p = turn(uv - at, f * 1.9 + sin(T * 0.7 + f) * 0.9) / (0.050 * z);
        float tip = 0.35 + 0.65 * abs(cos(T * (0.8 + h) + f * 2.0));    // tumbling, seen edge-on and face-on
        p.y /= tip;
        float shape = length(vec2(p.x, p.y + 0.28 * p.x * p.x)) + 0.22 * smoothstep(0.35, 0.0, abs(p.x)) * smoothstep(0.4, 1.0, p.y);
        float soft = 0.03 + 0.30 * abs(z - 1.15);
        float a = smoothstep(1.0 + soft * 0.5, 1.0 - soft, shape);
        float curl = clamp(0.55 + 0.45 * p.y - 0.25 * p.x + 0.25 * shape, 0.0, 1.2);
        float vein = 0.93 + 0.10 * (noise2(vec2(p.x * 9.0, p.y * 1.6) + f * 7.0) - 0.5);
        vec3 rose = mix(vec3(0.16, 0.004, 0.018), vec3(0.78, 0.045, 0.085), curl) * vein * (0.35 + 0.65 * smoothstep(0.65, -0.45, at.y));
        c = mix(c, rose + vec3(0.30, 0.08, 0.03) * pow(clamp(shape, 0.0, 1.0), 5.0) * 0.5, a * smoothstep(0.0, 0.05, along) * 0.96);
    }
    return c;
}

vec3 love(vec2 uv) {
    vec3 c = mix(vec3(0.040, 0.010, 0.012), vec3(0.012, 0.004, 0.008), smoothstep(-0.4, 0.5, uv.y));
    for (int i = 0; i < 26; i++) {
        float f = float(i);
        vec2 at = vec2(hash1(f * 2.1) * 2.4 - 1.2, hash1(f * 4.7 + 1.0) * 1.0 - 0.38) + 0.014 * vec2(sin(T * 0.2 + f), cos(T * 0.17 + f * 1.3));
        float r = 0.028 + 0.058 * hash1(f * 9.1);
        float glim = 0.7 + 0.3 * sin(T * (0.7 + hash1(f)) + f);
        c += mix(vec3(1.0, 0.50, 0.18), vec3(1.0, 0.28, 0.22), hash1(f * 6.0)) * disc(uv - at, r) * 0.17 * glim;
    }
    float table = -0.385;
    vec2 q = uv;
    float mir = 1.0;
    if (uv.y < table) { q.y = 2.0 * table - uv.y; mir = 0.30 * exp(-(table - uv.y) * 5.0); q.x += (noise2(vec2(uv.x * 60.0, uv.y * 14.0)) - 0.5) * 0.012; }
    vec3 k = c;
    k = candle(q, vec2(-0.60, -0.10), 0.20, 1.0, k);
    k = candle(q, vec2(-0.40, -0.215), 0.155, 2.0, k);
    k = candle(q, vec2(0.66, -0.055), 0.215, 3.0, k);
    k = candle(q, vec2(0.45, -0.235), 0.145, 4.0, k);
    if (uv.y < table) k = k * mir + vec3(0.030, 0.012, 0.008) * (0.6 + 0.5 * fbm2(uv * vec2(5.0, 40.0), 4));
    return petals(uv, k);
}

// ---------------------------------------------------------------- a concert, from the crowd

vec3 concert(vec2 uv) {
    vec3 c = mix(vec3(0.045, 0.018, 0.060), vec3(0.008, 0.006, 0.018), smoothstep(-0.3, 0.45, uv.y));
    float haze = 0.55 + 0.9 * fbm2(uv * vec2(1.9, 2.6) + vec2(T * 0.07, -T * 0.035), 5);
    vec3 beams = vec3(0.0);
    for (int i = 0; i < 9; i++) {
        float f = float(i);
        vec2 from = vec2((f - 4.0) * 0.215, 0.445 + 0.014 * mod(f, 2.0));
        float swing = sin(T * 0.55 + f * 0.75) * 0.55 + sin(T * 0.23 + f * 1.9) * 0.22;
        vec2 d = uv - from;
        vec2 q = turn(d, swing);
        float len = max(0.0, -q.y);
        float w = 0.010 + len * 0.095;
        float core = exp(-sq(q.x / w)) * step(q.y, 0.0);
        float dust = haze * (0.65 + 0.7 * noise2(vec2(q.x * 26.0, q.y * 7.0 + T * 0.5) + f * 9.0));
        vec3 hue = mix(mix(vec3(0.20, 0.32, 1.0), vec3(1.0, 0.16, 0.60), 0.5 + 0.5 * sin(f * 1.1 + T * 0.21)), vec3(1.0, 0.62, 0.30), step(6.5, mod(f + floor(T * 0.12) * 2.0, 9.0)));
        beams += hue * core * dust * (0.62 / (1.0 + len * 2.0)) * (0.65 + 0.75 * BEAT);
        float lens = length(d);
        beams += (hue * 0.5 + 0.5) * (disc(d, 0.0105) * 1.8 + exp(-lens * 46.0) * 0.9 + 0.0011 / (sq(d.y * 9.0) + abs(d.x) * 0.55 + 0.012)) * (0.7 + 0.5 * BEAT);
    }
    c += beams;
    // Stage wash behind the crowd.
    float wash = exp(-sq((uv.y + 0.155) * 5.6)) * exp(-sq(uv.x * 0.95));
    c += mix(vec3(0.95, 0.26, 0.50), vec3(0.95, 0.60, 0.42), 0.5 + 0.5 * sin(T * 0.31)) * wash * haze * (0.20 + 0.22 * BEAT);
    // Truss.
    float truss = smoothstep(0.012, 0.009, abs(uv.y - 0.468)) + smoothstep(0.0035, 0.002, abs(abs(uv.y - 0.468) - 0.018));
    c = mix(c, vec3(0.010), clamp(truss, 0.0, 1.0) * 0.8);
    // The crowd: rows of heads and shoulders, some with hands up, rim-lit by the stage.
    for (int row = 0; row < 4; row++) {
        float r = float(row);
        float s = 15.0 - r * 3.1;
        float base = -0.235 - r * 0.062;
        float x = uv.x * s + r * 5.7;
        float shade = 0.0, rimLight = 0.0;
        for (int n = -1; n <= 1; n++) {
            float id = floor(x) + float(n);
            float h = hash1(id * 1.7 + r * 13.0), h2 = hash1(id * 3.9 + r * 5.0);
            float jump = (0.35 + 0.65 * h2) * abs(sin(T * 2.6 + h * 2.0)) * 0.10 + BEAT * 0.05;
            vec2 p = vec2(x - id - 0.5 - (h - 0.5) * 0.4, (uv.y - base) * s - jump - (h2 - 0.5) * 0.35);
            float head = length((p - vec2(0.0, 0.10)) * vec2(1.12, 0.90)) - 0.215;
            float neck = max(abs(p.x) - 0.085, max(p.y - 0.0, -p.y - 0.5));
            float shoulders = length(max(abs(p - vec2(0.0, -1.42)) - vec2(0.20, 0.78), 0.0)) - 0.27;
            float body = min(min(head, neck), shoulders);
            if (h > 0.52) {
                float sg = h2 > 0.5 ? 1.0 : -1.0;
                float wave = sin(T * 2.6 + h * 9.0) * 0.10;
                vec2 a = vec2(sg * 0.40, -0.55), b = vec2(sg * (0.46 + wave), 0.10), e = vec2(sg * (0.30 + wave * 1.8), 0.72 + 0.2 * h2);
                vec2 ab = b - a, pa = p - a;
                float arm = length(pa - ab * clamp(dot(pa, ab) / dot(ab, ab), 0.0, 1.0)) - 0.090;
                vec2 be = e - b, pb = p - b;
                float k = clamp(dot(pb, be) / dot(be, be), 0.0, 1.0);
                arm = min(arm, length(pb - be * k) - (0.078 - 0.022 * k));
                arm = min(arm, length((p - e - vec2(0.0, 0.06)) * vec2(1.25, 0.85)) - 0.078);
                body = min(body, arm);
            }
            float a1 = smoothstep(0.020 + 0.012 * r, -0.020 - 0.012 * r, body);
            float edge = smoothstep(-0.050, 0.0, body) * a1 * smoothstep(0.02, 0.34, p.y);
            rimLight = mix(rimLight, edge, a1);
            shade = max(shade, a1);
        }
        vec3 dark = vec3(0.007, 0.004, 0.009) * (1.0 - r * 0.22);
        c = mix(c, dark + vec3(0.85, 0.30, 0.50) * rimLight * (0.20 - 0.045 * r) * (0.7 + 0.6 * BEAT), shade);
        c += vec3(0.30, 0.09, 0.17) * haze * wash * 0.05;
    }
    return c;
}

// ---------------------------------------------------------------- snow falling on a pine wood

float pineRow(vec2 uv, float s, float seed) {
    float x = uv.x * s + seed * 7.0;
    float best = 0.0;
    for (int n = -1; n <= 1; n++) {
        float id = floor(x) + float(n);
        float h = hash1(id * 2.3 + seed);
        float tall = 0.9 + 1.1 * h;
        vec2 p = vec2(x - id - 0.5 - (h - 0.5) * 0.5, uv.y * s);
        float up = clamp(p.y / tall, 0.0, 1.0);
        float tier = fract(up * 13.0 + 0.9 * abs(p.x) + 0.35 * hash1(id + floor(up * 13.0)));
        float ragged = noise2(vec2(p.x * 17.0, p.y * 19.0) + id * 3.0) + 0.5 * noise2(vec2(p.x * 41.0, p.y * 44.0) + id);
        float w = pow(1.0 - up, 0.85) * 0.40 * (0.62 + 0.38 * (1.0 - tier)) + (0.10 * (1.0 - up) + 0.012) * (ragged - 0.85);
        float a = smoothstep(0.012, -0.012, abs(p.x) - w) * step(p.y, tall);
        best = max(best, a);
    }
    return best;
}

vec3 snow(vec2 uv) {
    vec3 c = mix(vec3(0.150, 0.185, 0.245), vec3(0.020, 0.030, 0.058), smoothstep(-0.15, 0.5, uv.y));
    c += vec3(0.30, 0.34, 0.42) * exp(-length((uv - vec2(-0.45, 0.27)) * vec2(1.0, 1.2)) * 3.6) * 0.55;
    float fogy = fbm2(vec2(uv.x * 1.4 + T * 0.015, uv.y * 3.0), 5);
    for (int k = 0; k < 5; k++) {
        float f = float(k);
        float base = -0.125 - f * 0.046 + 0.018 * sin(uv.x * (2.0 + f) + f * 2.0);
        float s = 13.0 - f * 2.35;
        vec2 p = vec2(uv.x, uv.y - base);
        float a = p.y < 0.0 ? 1.0 : pineRow(p, s, f + 1.0);
        vec3 far = vec3(0.115, 0.145, 0.200), near = vec3(0.010, 0.015, 0.024);
        vec3 tree = mix(far, near, 0.18 + f * 0.20);
        // Snow lying on the tops of the branches.
        float load = smoothstep(0.52, 0.70, fbm2(vec2(uv.x * s * 8.0, uv.y * s * 17.0) + f * 5.0, 4)) * smoothstep(0.35, 0.7, noise2(vec2(uv.x * s * 30.0, uv.y * s * 30.0)));
        tree += vec3(0.26, 0.31, 0.40) * load * (0.12 + 0.09 * f);
        if (p.y < 0.0) {
            float drift = fbm2(vec2(uv.x * (3.0 + f), p.y * 22.0 + f * 4.0), 4);
            tree = mix(vec3(0.150, 0.180, 0.240), vec3(0.245, 0.290, 0.370), drift) * (0.95 - f * 0.05);
        }
        c = mix(c, tree, a);
        c = mix(c, vec3(0.150, 0.180, 0.235), smoothstep(0.10, -0.03, abs(p.y)) * (0.30 - 0.05 * f) * (0.5 + fogy));
    }
    for (int k = 0; k < 7; k++) {
        float f = float(k);
        float s = 26.0 / (1.0 + f * 0.75);
        vec2 q = uv * s;
        q.y += T * (0.85 + 0.16 * f) * (1.0 + 0.12 * f);
        q.x += T * 0.28 + sin(q.y * 0.33 + f) * 0.55;
        vec2 id = floor(q), h = hash22(id + f * 23.0);
        vec2 d = fract(q) - 0.22 - 0.56 * h;
        d.x += 0.06 * sin(T * 1.6 + h.y * 30.0);
        float r = 0.030 + 0.085 * h.x * h.x;
        float soft = 0.35 + 0.65 * smoothstep(2.0, 6.0, f);
        float flake = smoothstep(r * (1.0 + soft), r * (1.0 - soft), length(d * vec2(1.0, 0.86))) * step(0.62, hash2(id * 1.7 + f));
        c += vec3(0.30, 0.34, 0.42) * flake * (0.75 - 0.08 * f);
    }
    return c;
}

// ---------------------------------------------------------------- picture

vec3 place(int which, vec2 uv) {
    if (which == 0) return night(uv);
    if (which == 1) return rain(uv);
    if (which == 2) return fire(uv);
    if (which == 3) return love(uv);
    if (which == 4) return sea(uv, 0.0);
    if (which == 5) return sunrise(uv);
    if (which == 6) return city(uv);
    if (which == 7) return concert(uv);
    if (which == 8) return snow(uv);
    return sea(uv, 1.0);
}

float exposure(int which) {
    if (which == 0) return 1.6;
    if (which == 1) return 1.25;
    if (which == 2) return 0.80;
    if (which == 3) return 0.85;
    if (which == 4) return 0.46;
    if (which == 5) return 0.50;
    if (which == 6) return 1.35;
    if (which == 7) return 0.95;
    if (which == 8) return 0.62;
    return 1.15;
}

vec3 film(vec3 x) {
    x = clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0);
    float grey = dot(x, vec3(0.2126, 0.7152, 0.0722));
    return clamp(mix(vec3(grey), x, 1.16), 0.0, 1.0);
}

void main() {
    vec2 uv = (gl_FragCoord.xy - 0.5 * u.frame.xy) / u.frame.y;
#ifdef FLIP
    uv.y = -uv.y;
#endif
    int a = int(u.pick.x + 0.5), b = int(u.pick.y + 0.5);
    float k = u.pick.z;
    vec3 c = vec3(0.0);
    if (k < 0.999) c += place(a, uv) * exposure(a) * (1.0 - k);
    if (k > 0.001) c += place(b, uv) * exposure(b) * k;
    c = film(c);
    c = pow(c, vec3(1.0 / 2.2));
    c = mix(c, c * c * (3.0 - 2.0 * c), 0.55);                      // a print's contrast: true blacks behind the words
    c *= 1.0 - 0.32 * smoothstep(0.45, 1.05, length(uv * vec2(0.85, 1.05)));
    c += (hash2(gl_FragCoord.xy + fract(T * 7.13) * 419.0) - 0.5) * 0.022;
    outColor = vec4(c, 1.0);
}
