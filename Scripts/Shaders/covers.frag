#version 450
// NOCTA covers: the album art in five looks. Shared with the Windows app (windows/renderer/backdrop.js).
layout(location = 0) out vec4 outColor;
layout(set = 0, binding = 0) uniform Cover {
    vec4 uFrame;   // width, height, time, beat
    vec4 uState;   // seconds since the song changed, look, is there an old cover, is there a new one
    vec4 uTone, uTone2;
};
layout(set = 0, binding = 1) uniform texture2D tOld;
layout(set = 0, binding = 2) uniform texture2D tNew;
layout(set = 0, binding = 3) uniform texture2D tGlyphs;
layout(set = 0, binding = 4) uniform sampler smooth_;
#define uAge uState.x
#define uLook uState.y
#define uHave uState.zw
#define T uFrame.z
#define BEAT uFrame.w
const vec2 GRID = vec2(96.0, 54.0);

float hash(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
float ss(float x) { x = clamp(x, 0.0, 1.0); return x * x * (3.0 - 2.0 * x); }

// The square cover filling a wide (or tall) screen.
vec2 fill(vec2 p) { float a = uFrame.x / uFrame.y; vec2 q = p - 0.5; if (a > 1.0) q.y /= a; else q.x *= a; return vec2(q.x + 0.5, 0.5 - q.y); }
vec3 blank(vec2 p) { return mix(uTone.rgb * 0.55, uTone2.rgb * 0.35, clamp(p.y + 0.3 * sin(p.x * 3.0 + T * 0.2), 0.0, 1.0)); }
vec3 oldAt(vec2 p, float lod) { return uHave.x > 0.5 ? textureLod(sampler2D(tOld, smooth_), fill(p), lod).rgb : blank(p); }
vec3 newAt(vec2 p, float lod) { return uHave.y > 0.5 ? textureLod(sampler2D(tNew, smooth_), fill(p), lod).rgb : blank(p); }

// One cell of the grid: its colour, still turning from the old cover to the new, and how mid-change it is.
vec4 cell(vec2 id) {
    vec2 p = (id + 0.5) / GRID;
    if (uAge > 3.4) return vec4(newAt(p, 2.6), 0.0);
    float k = ss((uAge - id.x / GRID.x * 0.9 - hash(id.x + id.y * GRID.x) * 0.5) / 1.1);
    return vec4(mix(oldAt(p, 2.6), newAt(p, 2.6), k), sin(k * 3.14159));
}
float light(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }

vec3 motion(vec2 p) {
    float z = 1.16 + 0.04 * sin(T * 0.13) + 0.012 * BEAT, r = 0.019 * sin(T * 0.07);
    vec2 q = p - 0.5; float a = uFrame.x / uFrame.y;
    q.x *= a; q = vec2(cos(r) * q.x - sin(r) * q.y, sin(r) * q.x + cos(r) * q.y); q.x /= a;
    q = q / z + 0.5 - vec2(0.024 * sin(T * 0.11), 0.026 * cos(T * 0.09));
    float melt = ss(uAge / 2.0);
    vec3 fresh = newAt(q, uAge < 2.6 ? 5.0 * (1.0 - melt) : 0.0);
    fresh += (1.0 - fresh) * newAt((p - 0.5) / 1.4 + 0.5 + vec2(0.034 * sin(T * 0.08), 0.03 * sin(T * 0.12)), 5.5) * 0.35;
    if (uAge < 2.6) {
        vec2 w = vec2(sin(p.y * 7.0 + T * 1.3), cos(p.x * 6.0 - T)) * 0.05 * melt;
        fresh = mix(oldAt((q - 0.5) / (1.0 + 0.3 * melt) + 0.5 + w, 5.5 * melt), fresh, ss((uAge - 0.25) / 1.9));
        float swirl = sin(min(1.0, uAge / 2.6) * 3.14159);
        float s = 0.5 + 0.5 * sin(length(p - 0.5 - 0.2 * vec2(cos(uAge * 1.3), sin(uAge * 1.1))) * 9.0 - uAge * 3.0);
        fresh = mix(fresh, mix(uTone.rgb, uTone2.rgb, s), 0.42 * swirl);
    }
    float sweep = fract(T * 0.045) * 1.8 - 0.4;
    return fresh + 0.05 * exp(-pow((p.x + p.y * 0.2 - sweep) * 5.0, 2.0));
}

void main() {
    vec2 px = gl_FragCoord.xy;
#ifdef FLIP
    px.y = uFrame.y - px.y;
#endif
    vec2 p = px / uFrame.xy, size = uFrame.xy / GRID;
    vec3 c = vec3(0.0);
    if (uLook < 0.5 || (uLook > 2.5 && uLook < 3.5)) {
        c = motion(p);
        if (uLook > 1.0) c *= 0.65;
    } else if (uLook < 1.5) {                                     // Microdots
        vec2 at = floor(px / size);
        for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
            vec2 id = at + vec2(float(i), float(j));
            if (id.x < 0.0 || id.y < 0.0 || id.x >= GRID.x || id.y >= GRID.y) continue;
            vec4 k = cell(id);
            float wobble = sin(T * 1.4 + id.x * 0.35 + id.y * 0.27);
            float r = min(size.x, size.y) * 0.52 * (0.22 + 0.78 * light(k.rgb)) * (1.0 + 0.16 * wobble + 0.4 * BEAT + 0.7 * k.a);
            vec2 o = (id + 0.5 + vec2(wobble * 0.12, wobble * 0.10) + k.a * 0.9 * vec2(sin(T * 7.0 + id.y * 31.0 + id.x), cos(T * 6.0 + id.x * 17.0 + id.y))) * size;
            c = mix(c, k.rgb, smoothstep(r + 0.75, r - 0.75, distance(px, o)));
        }
    } else if (uLook < 2.5) {                                     // Codestyle: 8 shades of character, then 12 scraps of code
        vec2 id = floor(px / size), f = fract(px / size);
        vec4 k = cell(id);
        float l = light(k.rgb), h = hash(id.y * 131.0 + id.x * 17.0), t = floor(T * 14.0) / 14.0, g;
        if (k.a > 0.05) g = floor(mod(h * 100.0 + t * 22.0, 20.0));
        else if (h > 0.5 && mod(floor(t * 2.0 + h * 8.0), 6.0) < 0.5) g = 8.0 + floor(mod(h * 100.0, 12.0));
        else g = min(7.0, floor(l * 8.0));
        float ink = textureLod(sampler2D(tGlyphs, smooth_), vec2((g + f.x) / 20.0, 1.0 - f.y), 0.5).a;
        c = min(vec3(1.0), k.rgb + 0.4 * k.a) * ink * min(1.0, 0.55 + 0.45 * l + 0.3 * BEAT) * step(0.08, max(l, k.a));
    } else {                                                      // Stitch
        vec2 id = floor(px / size), f = (fract(px / size) - 0.5) * size;
        vec4 k = cell(id);
        float h = hash(id.y * 97.0 + id.x * 13.0), w = min(size.x, size.y) * 0.125;
        f.y -= k.a * size.y * 0.35 * (h - 0.5);
        vec2 e = size * 0.3;
        float d1 = length(f - e * clamp(dot(f, e) / dot(e, e), -1.0, 1.0));
        vec2 e2 = vec2(e.x, -e.y);
        float d2 = length(f - e2 * clamp(dot(f, e2) / dot(e2, e2), -1.0, 1.0));
        vec3 thread = k.rgb * (0.88 + 0.2 * h + 0.25 * k.a + 0.1 * BEAT);
        c = vec3(0.08, 0.075, 0.07);
        c = mix(c, thread * 0.72 * (1.25 - 0.5 * d1 / w), smoothstep(w + 0.6, w - 0.6, d1));
        c = mix(c, thread * (1.2 - 0.45 * d2 / w), smoothstep(w + 0.6, w - 0.6, d2));
    }
    outColor = vec4(c, 1.0);
}