// Generated from Scripts/Shaders/scenes.frag (see the note at the top of that file). Edit that file, not this one.
// The Metal code is compiled when the app starts, so the app stays a single file with no resources to lose.
enum SceneShaders {
    static let source = #"""
// language: metal2.0
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct Scene {
 metal::float4 frame;
 metal::float4 pick;
};
struct FragmentOutput {
 metal::float4 outColor;
};

float hash1_(
 float n
) {
 float n_1 = {};
 n_1 = n;
 float _e8 = n_1;
 return metal::fract(metal::sin(_e8) * 43758.547);
}

float hash2_(
 metal::float2 p
) {
 metal::float2 p_1 = {};
 metal::float3 q = {};
 p_1 = p;
 metal::float2 _e8 = p_1;
 metal::float2 _e10 = p_1;
 metal::float2 _e12 = p_1;
 q = metal::fract(metal::float3(_e8.x, _e10.y, _e12.x) * 0.1031);
 metal::float3 _e19 = q;
 metal::float3 _e20 = q;
 metal::float3 _e21 = q;
 q = _e19 + metal::float3(metal::dot(_e20, _e21.yzx + metal::float3(33.33)));
 metal::float3 _e29 = q;
 metal::float3 _e31 = q;
 metal::float3 _e34 = q;
 return metal::fract((_e29.x + _e31.y) * _e34.z);
}

metal::float2 hash22_(
 metal::float2 p_2
) {
 metal::float2 p_3 = {};
 p_3 = p_2;
 metal::float2 _e8 = p_3;
 float _e9 = hash2_(_e8);
 metal::float2 _e10 = p_3;
 float _e14 = hash2_(_e10 + metal::float2(57.31));
 return metal::float2(_e9, _e14);
}

float hash3_(
 metal::float3 p_4
) {
 metal::float3 p_5 = {};
 p_5 = p_4;
 metal::float3 _e8 = p_5;
 p_5 = metal::fract(_e8 * 0.1031);
 metal::float3 _e12 = p_5;
 metal::float3 _e13 = p_5;
 metal::float3 _e14 = p_5;
 p_5 = _e12 + metal::float3(metal::dot(_e13, _e14.zyx + metal::float3(31.32)));
 metal::float3 _e22 = p_5;
 metal::float3 _e24 = p_5;
 metal::float3 _e27 = p_5;
 return metal::fract((_e22.x + _e24.y) * _e27.z);
}

float noise2_(
 metal::float2 p_6
) {
 metal::float2 p_7 = {};
 metal::float2 i = {};
 metal::float2 f = {};
 p_7 = p_6;
 metal::float2 _e8 = p_7;
 i = metal::floor(_e8);
 metal::float2 _e11 = p_7;
 f = metal::fract(_e11);
 metal::float2 _e14 = f;
 metal::float2 _e15 = f;
 metal::float2 _e19 = f;
 f = (_e14 * _e15) * (metal::float2(3.0) - (2.0 * _e19));
 metal::float2 _e24 = i;
 float _e25 = hash2_(_e24);
 metal::float2 _e26 = i;
 float _e31 = hash2_(_e26 + metal::float2(1.0, 0.0));
 metal::float2 _e32 = f;
 metal::float2 _e35 = i;
 float _e40 = hash2_(_e35 + metal::float2(0.0, 1.0));
 metal::float2 _e41 = i;
 float _e46 = hash2_(_e41 + metal::float2(1.0, 1.0));
 metal::float2 _e47 = f;
 metal::float2 _e50 = f;
 return metal::mix(metal::mix(_e25, _e31, _e32.x), metal::mix(_e40, _e46, _e47.x), _e50.y);
}

float noise3_(
 metal::float3 p_8
) {
 metal::float3 p_9 = {};
 metal::float3 i_1 = {};
 metal::float3 f_1 = {};
 float a = {};
 float b = {};
 p_9 = p_8;
 metal::float3 _e8 = p_9;
 i_1 = metal::floor(_e8);
 metal::float3 _e11 = p_9;
 f_1 = metal::fract(_e11);
 metal::float3 _e14 = f_1;
 metal::float3 _e15 = f_1;
 metal::float3 _e19 = f_1;
 f_1 = (_e14 * _e15) * (metal::float3(3.0) - (2.0 * _e19));
 metal::float3 _e24 = i_1;
 float _e25 = hash3_(_e24);
 metal::float3 _e26 = i_1;
 float _e32 = hash3_(_e26 + metal::float3(1.0, 0.0, 0.0));
 metal::float3 _e33 = f_1;
 metal::float3 _e36 = i_1;
 float _e42 = hash3_(_e36 + metal::float3(0.0, 1.0, 0.0));
 metal::float3 _e43 = i_1;
 float _e49 = hash3_(_e43 + metal::float3(1.0, 1.0, 0.0));
 metal::float3 _e50 = f_1;
 metal::float3 _e53 = f_1;
 a = metal::mix(metal::mix(_e25, _e32, _e33.x), metal::mix(_e42, _e49, _e50.x), _e53.y);
 metal::float3 _e57 = i_1;
 float _e63 = hash3_(_e57 + metal::float3(0.0, 0.0, 1.0));
 metal::float3 _e64 = i_1;
 float _e70 = hash3_(_e64 + metal::float3(1.0, 0.0, 1.0));
 metal::float3 _e71 = f_1;
 metal::float3 _e74 = i_1;
 float _e80 = hash3_(_e74 + metal::float3(0.0, 1.0, 1.0));
 metal::float3 _e81 = i_1;
 float _e87 = hash3_(_e81 + metal::float3(1.0, 1.0, 1.0));
 metal::float3 _e88 = f_1;
 metal::float3 _e91 = f_1;
 b = metal::mix(metal::mix(_e63, _e70, _e71.x), metal::mix(_e80, _e87, _e88.x), _e91.y);
 float _e95 = a;
 float _e96 = b;
 metal::float3 _e97 = f_1;
 return metal::mix(_e95, _e96, _e97.z);
}

metal::float2 turn(
 metal::float2 p_10,
 float a_1
) {
 metal::float2 p_11 = {};
 float a_2 = {};
 float c = {};
 float s = {};
 p_11 = p_10;
 a_2 = a_1;
 float _e10 = a_2;
 c = metal::cos(_e10);
 float _e13 = a_2;
 s = metal::sin(_e13);
 float _e16 = c;
 metal::float2 _e17 = p_11;
 float _e20 = s;
 metal::float2 _e21 = p_11;
 float _e25 = s;
 metal::float2 _e26 = p_11;
 float _e29 = c;
 metal::float2 _e30 = p_11;
 return metal::float2((_e16 * _e17.x) - (_e20 * _e21.y), (_e25 * _e26.x) + (_e29 * _e30.y));
}

float fbm2_(
 metal::float2 p_12,
 int n_2
) {
 metal::float2 p_13 = {};
 int n_3 = {};
 float a_3 = 0.5;
 float s_1 = 0.0;
 int i_2 = 0;
 p_13 = p_12;
 n_3 = n_2;
 uint2 loop_bound = uint2(4294967295u);
 bool loop_init = true;
 while(true) {
  if (metal::all(loop_bound == uint2(0u))) { break; }
  loop_bound -= uint2(loop_bound.y == 0u, 1u);
  if (!loop_init) {
   int _e20 = i_2;
   i_2 = as_type<int>(as_type<uint>(_e20) + as_type<uint>(1));
  }
  loop_init = false;
  int _e16 = i_2;
  int _e17 = n_3;
  if (!((_e16 < _e17))) {
   break;
  }
  {
   float _e23 = s_1;
   float _e24 = a_3;
   metal::float2 _e25 = p_13;
   float _e26 = noise2_(_e25);
   s_1 = _e23 + (_e24 * _e26);
   metal::float2 _e29 = p_13;
   metal::float2 _e31 = turn(_e29, 0.6);
   p_13 = (_e31 * 2.03) + metal::float2(17.1);
   float _e37 = a_3;
   a_3 = _e37 * 0.5;
  }
 }
 float _e40 = s_1;
 return _e40;
}

float fbm3_(
 metal::float3 p_14,
 int n_4
) {
 metal::float3 p_15 = {};
 int n_5 = {};
 float a_4 = 0.5;
 float s_2 = 0.0;
 int i_3 = 0;
 p_15 = p_14;
 n_5 = n_4;
 uint2 loop_bound_1 = uint2(4294967295u);
 bool loop_init_1 = true;
 while(true) {
  if (metal::all(loop_bound_1 == uint2(0u))) { break; }
  loop_bound_1 -= uint2(loop_bound_1.y == 0u, 1u);
  if (!loop_init_1) {
   int _e20 = i_3;
   i_3 = as_type<int>(as_type<uint>(_e20) + as_type<uint>(1));
  }
  loop_init_1 = false;
  int _e16 = i_3;
  int _e17 = n_5;
  if (!((_e16 < _e17))) {
   break;
  }
  {
   float _e23 = s_2;
   float _e24 = a_4;
   metal::float3 _e25 = p_15;
   float _e26 = noise3_(_e25);
   s_2 = _e23 + (_e24 * _e26);
   metal::float3 _e29 = p_15;
   p_15 = (_e29 * 2.02) + metal::float3(11.3);
   float _e35 = a_4;
   a_4 = _e35 * 0.5;
  }
 }
 float _e38 = s_2;
 return _e38;
}

float sq(
 float x
) {
 float x_1 = {};
 x_1 = x;
 float _e8 = x_1;
 float _e9 = x_1;
 return _e8 * _e9;
}

metal::float3 sunsetSky(
 metal::float3 rd,
 metal::float3 sun
) {
 metal::float3 rd_1 = {};
 metal::float3 sun_1 = {};
 float y = {};
 float toward = {};
 metal::float3 high = metal::float3(0.045, 0.1, 0.24);
 metal::float3 mid = metal::float3(0.42, 0.24, 0.3);
 metal::float3 low = metal::float3(1.0, 0.42, 0.13);
 metal::float3 c_1 = {};
 rd_1 = rd;
 sun_1 = sun;
 metal::float3 _e10 = rd_1;
 y = metal::max(_e10.y, 0.0);
 metal::float3 _e15 = rd_1;
 metal::float3 _e16 = sun_1;
 toward = metal::max(metal::dot(_e15, _e16), 0.0);
 metal::float3 _e36 = low;
 metal::float3 _e37 = mid;
 float _e40 = y;
 c_1 = metal::mix(_e36, _e37, metal::float3(metal::smoothstep(0.0, 0.17, _e40)));
 metal::float3 _e45 = c_1;
 metal::float3 _e46 = high;
 float _e49 = y;
 c_1 = metal::mix(_e45, _e46, metal::float3(metal::smoothstep(0.08, 0.55, _e49)));
 metal::float3 _e53 = c_1;
 float _e56 = toward;
 float _e58 = toward;
 c_1 = _e53 * (0.45 + ((0.75 * _e56) * _e58));
 metal::float3 _e62 = c_1;
 float _e67 = toward;
 c_1 = _e62 + ((metal::float3(1.0, 0.45, 0.15) * metal::pow(_e67, 8.0)) * 0.55);
 metal::float3 _e74 = c_1;
 float _e79 = toward;
 c_1 = _e74 + ((metal::float3(1.0, 0.62, 0.3) * metal::pow(_e79, 90.0)) * 1.3);
 metal::float3 _e86 = c_1;
 metal::float3 _e93 = rd_1;
 metal::float3 _e94 = sun_1;
 c_1 = _e86 + ((metal::float3(1.0, 0.85, 0.6) * metal::smoothstep(0.99955, 0.9998, metal::dot(_e93, _e94))) * 14.0);
 metal::float3 _e101 = c_1;
 return _e101;
}

metal::float3 cloudLayer(
 metal::float3 base,
 metal::float3 rd_2,
 metal::float3 sun_2,
 float cover,
 metal::float3 lit,
 metal::float3 shade,
 constant Scene& u
) {
 metal::float3 base_1 = {};
 metal::float3 rd_3 = {};
 metal::float3 sun_3 = {};
 float cover_1 = {};
 metal::float3 lit_1 = {};
 metal::float3 shade_1 = {};
 metal::float2 p_16 = {};
 float d = {};
 float a_5 = {};
 float ahead = {};
 float light = {};
 float edge = {};
 float toward_1 = {};
 metal::float3 c_2 = {};
 base_1 = base;
 rd_3 = rd_2;
 sun_3 = sun_2;
 cover_1 = cover;
 lit_1 = lit;
 shade_1 = shade;
 metal::float3 _e18 = rd_3;
 if (_e18.y < 0.015) {
  metal::float3 _e22 = base_1;
  return _e22;
 }
 metal::float3 _e23 = rd_3;
 metal::float3 _e25 = rd_3;
 Scene _e33 = u;
 Scene _e38 = u;
 p_16 = ((_e23.xz / metal::float2(_e25.y + 0.07)) * 0.75) + metal::float2(_e33.frame.z * 0.008, _e38.frame.z * 0.004);
 metal::float2 _e46 = p_16;
 metal::float2 _e48 = p_16;
 float _e52 = fbm2_(_e48 * 1.6, 3);
 float _e57 = fbm2_(_e46 + metal::float2(0.5 * _e52), 6);
 d = _e57;
 float _e59 = cover_1;
 float _e60 = cover_1;
 float _e63 = d;
 a_5 = metal::smoothstep(_e59, _e60 + 0.32, _e63);
 metal::float2 _e66 = p_16;
 metal::float3 _e67 = sun_3;
 metal::float2 _e73 = p_16;
 metal::float3 _e74 = sun_3;
 float _e82 = fbm2_((_e73 + (_e74.xz * 0.16)) * 1.6, 3);
 float _e87 = fbm2_((_e66 + (_e67.xz * 0.16)) + metal::float2(0.5 * _e82), 4);
 ahead = _e87;
 float _e89 = d;
 float _e90 = ahead;
 light = metal::clamp(((_e89 - _e90) * 3.2) + 0.42, 0.0, 1.0);
 float _e100 = a_5;
 float _e102 = a_5;
 edge = (_e100 * (1.0 - _e102)) * 4.0;
 metal::float3 _e108 = rd_3;
 metal::float3 _e109 = sun_3;
 toward_1 = metal::pow(metal::max(metal::dot(_e108, _e109), 0.0), 6.0);
 metal::float3 _e116 = shade_1;
 metal::float3 _e117 = lit_1;
 float _e118 = light;
 metal::float3 _e121 = lit_1;
 float _e122 = edge;
 float _e124 = toward_1;
 c_2 = metal::mix(_e116, _e117, metal::float3(_e118)) + (((_e121 * _e122) * _e124) * 1.6);
 metal::float3 _e130 = base_1;
 metal::float3 _e131 = c_2;
 float _e132 = a_5;
 metal::float3 _e135 = rd_3;
 return metal::mix(_e130, _e131, metal::float3((_e132 * metal::smoothstep(0.015, 0.16, _e135.y)) * 0.95));
}

float seaHeight(
 metal::float2 p_17,
 int n_6,
 float rough,
 constant Scene& u
) {
 metal::float2 p_18 = {};
 int n_7 = {};
 float rough_1 = {};
 float angle = 0.0;
 float freq = 1.0;
 float speed = 1.6;
 float weight = 1.0;
 float total = 0.0;
 float sum = 0.0;
 int i_4 = 0;
 metal::float2 d_1 = {};
 float x_2 = {};
 float w = {};
 p_18 = p_17;
 n_7 = n_6;
 rough_1 = rough;
 uint2 loop_bound_2 = uint2(4294967295u);
 bool loop_init_2 = true;
 while(true) {
  if (metal::all(loop_bound_2 == uint2(0u))) { break; }
  loop_bound_2 -= uint2(loop_bound_2.y == 0u, 1u);
  if (!loop_init_2) {
   int _e30 = i_4;
   i_4 = as_type<int>(as_type<uint>(_e30) + as_type<uint>(1));
  }
  loop_init_2 = false;
  int _e26 = i_4;
  int _e27 = n_7;
  if (!((_e26 < _e27))) {
   break;
  }
  {
   float _e33 = angle;
   float _e35 = angle;
   d_1 = metal::float2(metal::sin(_e33), metal::cos(_e35));
   metal::float2 _e39 = d_1;
   metal::float2 _e40 = p_18;
   float _e42 = freq;
   Scene _e44 = u;
   float _e47 = speed;
   x_2 = (metal::dot(_e39, _e40) * _e42) + (_e44.frame.z * _e47);
   float _e51 = x_2;
   w = metal::exp(metal::sin(_e51) - 1.0);
   metal::float2 _e57 = p_18;
   metal::float2 _e58 = d_1;
   float _e59 = w;
   float _e61 = x_2;
   float _e64 = weight;
   p_18 = _e57 - ((((_e58 * _e59) * metal::cos(_e61)) * _e64) * 0.38);
   float _e69 = total;
   float _e70 = w;
   float _e71 = weight;
   total = _e69 + (_e70 * _e71);
   float _e74 = sum;
   float _e75 = weight;
   sum = _e74 + _e75;
   float _e77 = weight;
   float _e79 = rough_1;
   weight = metal::mix(_e77, 0.0, _e79);
   float _e81 = freq;
   freq = _e81 * 1.18;
   float _e84 = speed;
   speed = _e84 * 1.07;
   float _e87 = angle;
   angle = _e87 + 1232.3999;
  }
 }
 float _e90 = total;
 float _e91 = sum;
 return _e90 / _e91;
}

metal::float3 sea(
 metal::float2 uv,
 float stormy,
 constant Scene& u
) {
 metal::float2 uv_1 = {};
 float stormy_1 = {};
 metal::float3 ro = {};
 float roll = {};
 metal::float3 rd_4 = {};
 metal::float3 sun_4 = metal::float3(0.15743694, 0.08363837, 0.98398083);
 float flash = {};
 metal::float3 sky = {};
 metal::float3 base_2 = {};
 float bx = {};
 float path = {};
 float bolt = {};
 metal::float3 color = {};
 float depth = {};
 float rough_2 = {};
 float far = {};
 float t = {};
 int i_5 = 0;
 metal::float3 p_19 = {};
 float h = {};
 float gap = {};
 metal::float3 p_20 = {};
 float s_3 = {};
 float e = {};
 int local = {};
 int detail = {};
 float h0_ = {};
 float hx = {};
 float hz = {};
 metal::float3 n_8 = {};
 metal::float3 r = {};
 float fresnel = {};
 metal::float3 mirrored = {};
 metal::float3 body = {};
 float through = {};
 float crest = {};
 float lace = {};
 metal::float3 local_1 = {};
 int k = 0;
 float z = {};
 metal::float2 q_1 = {};
 metal::float2 id = {};
 float drop = {};
 uv_1 = uv;
 stormy_1 = stormy;
 Scene _e10 = u;
 float _e17 = stormy_1;
 Scene _e20 = u;
 Scene _e28 = u;
 ro = metal::float3(_e10.frame.z * 0.25, metal::mix(1.55, 2.1, _e17) + (0.12 * metal::sin(_e20.frame.z * 0.5)), _e28.frame.z * 0.12);
 Scene _e35 = u;
 float _e43 = stormy_1;
 roll = metal::sin(_e35.frame.z * 0.37) * metal::mix(0.012, 0.035, _e43);
 metal::float2 _e47 = uv_1;
 float _e48 = roll;
 metal::float2 _e49 = turn(_e47, _e48);
 uv_1 = _e49;
 metal::float2 _e50 = uv_1;
 metal::float2 _e52 = uv_1;
 Scene _e57 = u;
 rd_4 = metal::normalize(metal::float3(_e50.x, (_e52.y - 0.02) + (0.015 * metal::sin(_e57.frame.z * 0.43)), 1.45));
 float _e79 = stormy_1;
 Scene _e81 = u;
 Scene _e89 = u;
 float _e96 = noise2_(metal::float2(metal::floor(_e81.frame.z * 11.0) * 0.37, metal::floor(_e89.frame.z * 0.27)));
 Scene _e106 = u;
 float _e112 = hash1_(metal::floor(_e106.frame.z * 0.27));
 flash = (_e79 * metal::pow(metal::max(0.0, _e96 - 0.62) * 2.6, 2.0)) * metal::step(0.66, _e112);
 float _e117 = stormy_1;
 if (_e117 > 0.5) {
  {
   metal::float3 _e130 = rd_4;
   base_2 = metal::mix(metal::float3(0.075, 0.09, 0.105), metal::float3(0.018, 0.022, 0.03), metal::float3(metal::smoothstep(0.0, 0.5, metal::max(_e130.y, 0.0))));
   metal::float3 _e138 = base_2;
   metal::float3 _e139 = rd_4;
   metal::float3 _e159 = cloudLayer(_e138, _e139, metal::float3(-0.24913645, 0.4982729, 0.83045477), 0.22, metal::float3(0.12, 0.135, 0.15), metal::float3(0.018, 0.021, 0.028), u);
   sky = _e159;
   metal::float3 _e160 = sky;
   float _e165 = flash;
   metal::float3 _e169 = rd_4;
   metal::float3 _e171 = rd_4;
   float _e182 = fbm2_((_e169.xz / metal::float2(metal::max(_e171.y, 0.0) + 0.1)) * 1.4, 4);
   sky = _e160 + ((metal::float3(0.55, 0.65, 0.95) * _e165) * (0.35 + (0.9 * _e182)));
   Scene _e187 = u;
   float _e195 = hash1_(metal::floor(_e187.frame.z * 0.27) + 3.0);
   bx = (_e195 - 0.5) * 1.5;
   float _e201 = bx;
   metal::float2 _e202 = uv_1;
   Scene _e206 = u;
   float _e216 = fbm2_(metal::float2(_e202.y * 5.0, metal::floor(_e206.frame.z * 0.27) * 7.0), 5);
   path = _e201 + ((_e216 - 0.5) * 0.5);
   metal::float2 _e224 = uv_1;
   float _e226 = path;
   metal::float2 _e235 = uv_1;
   bolt = (0.0016 / (metal::abs(_e224.x - _e226) + 0.0008)) * metal::smoothstep(-0.02, 0.05, _e235.y);
   metal::float3 _e240 = sky;
   float _e245 = bolt;
   float _e247 = flash;
   sky = _e240 + (((metal::float3(0.7, 0.8, 1.0) * _e245) * _e247) * 3.0);
  }
 } else {
  {
   metal::float3 _e252 = rd_4;
   metal::float3 _e253 = sun_4;
   metal::float3 _e254 = sunsetSky(_e252, _e253);
   metal::float3 _e255 = rd_4;
   metal::float3 _e256 = sun_4;
   metal::float3 _e266 = cloudLayer(_e254, _e255, _e256, 0.4, metal::float3(1.15, 0.55, 0.3), metal::float3(0.13, 0.1, 0.17), u);
   sky = _e266;
  }
 }
 metal::float3 _e267 = sky;
 color = _e267;
 metal::float3 _e269 = rd_4;
 if (_e269.y < 0.012) {
  {
   float _e275 = stormy_1;
   depth = metal::mix(0.62, 1.25, _e275);
   float _e280 = stormy_1;
   rough_2 = metal::mix(0.2, 0.17, _e280);
   metal::float3 _e283 = ro;
   metal::float3 _e286 = rd_4;
   far = _e283.y / metal::max(0.0008, -(_e286.y));
   metal::float3 _e293 = ro;
   float _e295 = depth;
   metal::float3 _e298 = rd_4;
   t = metal::max(0.0, (_e293.y - _e295) / metal::max(0.0008, -(_e298.y)));
   uint2 loop_bound_3 = uint2(4294967295u);
   bool loop_init_3 = true;
   while(true) {
    if (metal::all(loop_bound_3 == uint2(0u))) { break; }
    loop_bound_3 -= uint2(loop_bound_3.y == 0u, 1u);
    if (!loop_init_3) {
     int _e311 = i_5;
     i_5 = as_type<int>(as_type<uint>(_e311) + as_type<uint>(1));
    }
    loop_init_3 = false;
    int _e307 = i_5;
    if (!((_e307 < 34))) {
     break;
    }
    {
     metal::float3 _e314 = ro;
     metal::float3 _e315 = rd_4;
     float _e316 = t;
     p_19 = _e314 + (_e315 * _e316);
     metal::float3 _e320 = p_19;
     float _e324 = stormy_1;
     float _e328 = rough_2;
     float _e329 = seaHeight(_e320.xz * metal::mix(1.0, 0.62, _e324), 11, _e328, u);
     float _e330 = depth;
     h = _e329 * _e330;
     metal::float3 _e333 = p_19;
     float _e335 = h;
     gap = _e333.y - _e335;
     float _e338 = gap;
     float _e340 = t;
     float _e343 = t;
     if ((_e338 < (0.004 * _e340)) || (_e343 > 220.0)) {
      break;
     }
     float _e347 = t;
     float _e348 = gap;
     t = _e347 + (_e348 * 0.75);
    }
   }
   float _e352 = t;
   t = metal::min(_e352, 240.0);
   metal::float3 _e355 = ro;
   metal::float3 _e356 = rd_4;
   float _e357 = t;
   p_20 = _e355 + (_e356 * _e357);
   float _e363 = stormy_1;
   s_3 = metal::mix(1.0, 0.62, _e363);
   float _e368 = t;
   e = 0.006 + (0.0022 * _e368);
   float _e372 = t;
   if (_e372 < 14.0) {
    local = 26;
   } else {
    local = 17;
   }
   int _e378 = local;
   detail = _e378;
   metal::float3 _e380 = p_20;
   float _e382 = s_3;
   int _e384 = detail;
   float _e385 = rough_2;
   float _e386 = seaHeight(_e380.xz * _e382, _e384, _e385, u);
   float _e387 = depth;
   h0_ = _e386 * _e387;
   metal::float3 _e390 = p_20;
   float _e392 = e;
   float _e396 = s_3;
   int _e398 = detail;
   float _e399 = rough_2;
   float _e400 = seaHeight((_e390.xz + metal::float2(_e392, 0.0)) * _e396, _e398, _e399, u);
   float _e401 = depth;
   hx = _e400 * _e401;
   metal::float3 _e404 = p_20;
   float _e407 = e;
   float _e410 = s_3;
   int _e412 = detail;
   float _e413 = rough_2;
   float _e414 = seaHeight((_e404.xz + metal::float2(0.0, _e407)) * _e410, _e412, _e413, u);
   float _e415 = depth;
   hz = _e414 * _e415;
   float _e418 = h0_;
   float _e419 = hx;
   float _e421 = e;
   float _e422 = h0_;
   float _e423 = hz;
   n_8 = metal::normalize(metal::float3(_e418 - _e419, _e421, _e422 - _e423));
   metal::float3 _e428 = n_8;
   float _e436 = t;
   n_8 = metal::normalize(metal::mix(_e428, metal::float3(0.0, 1.0, 0.0), metal::float3(0.75 * metal::smoothstep(8.0, 160.0, _e436))));
   metal::float3 _e442 = rd_4;
   metal::float3 _e443 = n_8;
   r = metal::reflect(_e442, _e443);
   metal::float3 _e447 = r;
   r.y = metal::abs(_e447.y);
   metal::float3 _e454 = n_8;
   metal::float3 _e455 = rd_4;
   fresnel = 0.02 + (0.98 * metal::pow(1.0 - metal::max(0.0, metal::dot(_e454, -(_e455))), 5.0));
   float _e467 = stormy_1;
   if (_e467 > 0.5) {
    {
     metal::float3 _e480 = r;
     float _e489 = flash;
     mirrored = metal::mix(metal::float3(0.085, 0.1, 0.115), metal::float3(0.03, 0.036, 0.045), metal::float3(metal::smoothstep(0.0, 0.5, _e480.y))) + ((metal::float3(0.4, 0.5, 0.75) * _e489) * 0.5);
     float _e502 = h0_;
     body = metal::float3(0.006, 0.016, 0.02) + (metal::float3(0.015, 0.045, 0.045) * _e502);
    }
   } else {
    {
     metal::float3 _e505 = r;
     metal::float3 _e506 = sun_4;
     metal::float3 _e507 = sunsetSky(_e505, _e506);
     mirrored = _e507;
     metal::float3 _e509 = rd_4;
     metal::float3 _e510 = sun_4;
     metal::float3 _e511 = n_8;
     float _e521 = h0_;
     through = metal::pow(metal::max(0.0, metal::dot(_e509, metal::normalize(_e510 + (_e511 * 0.25)))), 3.0) * metal::max(0.0, _e521 - 0.12);
     float _e535 = through;
     body = metal::float3(0.004, 0.017, 0.028) + ((metal::float3(0.02, 0.16, 0.13) * _e535) * 1.1);
     metal::float3 _e540 = mirrored;
     metal::float3 _e546 = r;
     metal::float3 _e547 = sun_4;
     mirrored = _e540 + ((metal::float3(1.0, 0.62, 0.32) * metal::pow(metal::max(0.0, metal::dot(_e546, _e547)), 420.0)) * 7.0);
    }
   }
   metal::float3 _e556 = body;
   metal::float3 _e557 = mirrored;
   float _e558 = fresnel;
   color = metal::mix(_e556, _e557, metal::float3(_e558));
   float _e563 = stormy_1;
   float _e567 = stormy_1;
   float _e569 = h0_;
   float _e570 = depth;
   crest = metal::smoothstep(metal::mix(0.5, 0.46, _e563), metal::mix(0.72, 0.7, _e567), _e569 / _e570);
   metal::float3 _e576 = p_20;
   Scene _e580 = u;
   float _e588 = fbm2_((_e576.xz * 5.0) + metal::float2(_e580.frame.z * 0.15), 5);
   float _e593 = t;
   lace = metal::smoothstep(0.42, 0.75, _e588) * (1.0 - metal::smoothstep(6.0, 60.0, _e593));
   metal::float3 _e598 = color;
   float _e599 = stormy_1;
   if (_e599 > 0.5) {
    float _e608 = flash;
    local_1 = metal::float3(0.2, 0.23, 0.25) * (1.0 + (3.0 * _e608));
   } else {
    local_1 = metal::float3(0.525, 0.336, 0.252);
   }
   metal::float3 _e623 = local_1;
   float _e624 = crest;
   float _e625 = lace;
   float _e629 = stormy_1;
   color = metal::mix(_e598, _e623, metal::float3((_e624 * _e625) * metal::mix(0.45, 0.85, _e629)));
   metal::float3 _e634 = color;
   metal::float3 _e635 = sky;
   float _e638 = t;
   color = metal::mix(_e634, _e635, metal::float3(metal::smoothstep(30.0, 230.0, _e638)));
  }
 }
 float _e642 = stormy_1;
 if (_e642 > 0.5) {
  {
   uint2 loop_bound_4 = uint2(4294967295u);
   bool loop_init_4 = true;
   while(true) {
    if (metal::all(loop_bound_4 == uint2(0u))) { break; }
    loop_bound_4 -= uint2(loop_bound_4.y == 0u, 1u);
    if (!loop_init_4) {
     int _e651 = k;
     k = as_type<int>(as_type<uint>(_e651) + as_type<uint>(1));
    }
    loop_init_4 = false;
    int _e647 = k;
    if (!((_e647 < 3))) {
     break;
    }
    {
     int _e655 = k;
     z = 1.0 + (static_cast<float>(_e655) * 0.8);
     metal::float2 _e661 = uv_1;
     metal::float2 _e663 = turn(_e661, 0.16);
     float _e668 = z;
     Scene _e671 = u;
     int _e675 = k;
     q_1 = ((_e663 * metal::float2(46.0, 3.0)) * _e668) + metal::float2(0.0, _e671.frame.z * (13.0 - (static_cast<float>(_e675) * 2.0)));
     metal::float2 _e684 = q_1;
     id = metal::floor(_e684);
     metal::float2 _e688 = id;
     int _e689 = k;
     float _e695 = hash2_(_e688 + metal::float2(static_cast<float>(_e689) * 19.0));
     metal::float2 _e699 = q_1;
     metal::float2 _e709 = q_1;
     metal::float2 _e716 = q_1;
     drop = ((metal::step(0.72, _e695) * metal::smoothstep(0.32, 0.0, metal::abs(metal::fract(_e699.x) - 0.5))) * metal::smoothstep(0.0, 0.4, metal::fract(_e709.y))) * metal::smoothstep(1.0, 0.6, metal::fract(_e716.y));
     metal::float3 _e722 = color;
     float _e727 = drop;
     float _e731 = z;
     float _e736 = flash;
     color = _e722 + ((((metal::float3(0.32, 0.38, 0.45) * _e727) * 0.06) / metal::float3(_e731)) * (1.0 + (4.0 * _e736)));
    }
   }
  }
 }
 metal::float3 _e741 = color;
 return _e741;
}

float cloudDensity(
 metal::float3 p_21,
 int n_9,
 constant Scene& u
) {
 metal::float3 p_22 = {};
 int n_10 = {};
 float shape = {};
 float floorH = {};
 p_22 = p_21;
 n_10 = n_9;
 metal::float3 _e11 = p_22;
 Scene _e13 = u;
 p_22.z = _e11.z + (_e13.frame.z * 0.35);
 metal::float3 _e19 = p_22;
 int _e25 = n_10;
 float _e26 = fbm3_(_e19 * metal::float3(0.62, 0.95, 0.62), _e25);
 shape = _e26;
 metal::float3 _e31 = p_22;
 floorH = metal::smoothstep(1.15, -0.9, _e31.y);
 float _e35 = shape;
 float _e39 = floorH;
 return metal::clamp(((_e35 - 0.655) + (0.34 * _e39)) * 4.6, 0.0, 1.0);
}

metal::float3 sunrise(
 metal::float2 uv_2,
 constant Scene& u,
 thread metal::float4& gl_FragCoord_1
) {
 metal::float2 uv_3 = {};
 metal::float3 ro_1 = metal::float3(0.0, 1.75, 0.0);
 metal::float3 rd_5 = {};
 metal::float3 sun_5 = metal::float3(-0.17602913, 0.11246305, 0.97793955);
 metal::float3 sky_1 = {};
 metal::float3 light_1 = metal::float3(0.0);
 float clear = 1.0;
 float toward_2 = {};
 float t_1 = {};
 int i_6 = 0;
 metal::float3 p_23 = {};
 float d_2 = {};
 float shadow = {};
 float lit_2 = {};
 metal::float3 c_3 = {};
 float a_6 = {};
 metal::float3 color_1 = {};
 uv_3 = uv_2;
 metal::float2 _e13 = uv_3;
 metal::float2 _e15 = uv_3;
 rd_5 = metal::normalize(metal::float3(_e13.x, _e15.y - 0.1, 1.35));
 metal::float3 _e34 = rd_5;
 metal::float3 _e35 = sun_5;
 metal::float3 _e36 = sunsetSky(_e34, _e35);
 metal::float3 _e37 = rd_5;
 metal::float3 _e38 = sun_5;
 metal::float3 _e48 = cloudLayer(_e36, _e37, _e38, 0.48, metal::float3(0.95, 0.4, 0.22), metal::float3(0.11, 0.075, 0.14), u);
 sky_1 = _e48;
 metal::float3 _e56 = rd_5;
 metal::float3 _e57 = sun_5;
 toward_2 = metal::pow(metal::max(0.0, metal::dot(_e56, _e57)), 5.0);
 metal::float4 _e66 = gl_FragCoord_1;
 Scene _e68 = u;
 float _e76 = hash2_(_e66.xy + metal::float2(metal::fract(_e68.frame.z) * 61.0));
 t_1 = 0.4 + (0.22 * _e76);
 metal::float3 _e80 = rd_5;
 if (_e80.y < 0.16) {
  {
   uint2 loop_bound_5 = uint2(4294967295u);
   bool loop_init_5 = true;
   while(true) {
    if (metal::all(loop_bound_5 == uint2(0u))) { break; }
    loop_bound_5 -= uint2(loop_bound_5.y == 0u, 1u);
    if (!loop_init_5) {
     int _e90 = i_6;
     i_6 = as_type<int>(as_type<uint>(_e90) + as_type<uint>(1));
    }
    loop_init_5 = false;
    int _e86 = i_6;
    if (!((_e86 < 52))) {
     break;
    }
    {
     metal::float3 _e93 = ro_1;
     metal::float3 _e94 = rd_5;
     float _e95 = t_1;
     p_23 = _e93 + (_e94 * _e95);
     metal::float3 _e99 = p_23;
     float _e104 = clear;
     float _e108 = t_1;
     if (((_e99.y < -2.2) || (_e104 < 0.03)) || (_e108 > 34.0)) {
      break;
     }
     metal::float3 _e112 = p_23;
     if (_e112.y < 1.3) {
      {
       metal::float3 _e116 = p_23;
       float _e118 = cloudDensity(_e116, 5, u);
       d_2 = _e118;
       float _e120 = d_2;
       if (_e120 > 0.01) {
        {
         metal::float3 _e123 = p_23;
         metal::float3 _e124 = sun_5;
         float _e129 = cloudDensity(_e123 + (_e124 * 0.75), 3, u);
         metal::float3 _e132 = p_23;
         metal::float3 _e133 = sun_5;
         float _e138 = cloudDensity(_e132 + (_e133 * 1.9), 3, u);
         shadow = (_e129 * 0.9) + (_e138 * 0.6);
         float _e143 = shadow;
         lit_2 = metal::exp(-(_e143) * 2.6);
         float _e159 = toward_2;
         float _e163 = lit_2;
         c_3 = metal::mix(metal::float3(0.06, 0.05, 0.11), metal::float3(1.05, 0.46, 0.22) * (0.42 + (1.1 * _e159)), metal::float3(_e163));
         metal::float3 _e167 = c_3;
         metal::float3 _e168 = rd_5;
         metal::float3 _e171 = rd_5;
         metal::float3 _e175 = sun_5;
         metal::float3 _e176 = sunsetSky(metal::normalize(metal::float3(_e168.x, 0.02, _e171.z)), _e175);
         float _e181 = t_1;
         c_3 = metal::mix(_e167, _e176 * 0.62, metal::float3(metal::smoothstep(9.0, 34.0, _e181)));
         float _e186 = d_2;
         float _e189 = t_1;
         metal::float3 _e200 = p_23;
         float _e207 = t_1;
         a_6 = ((1.0 - metal::exp((-(_e186) * (0.35 + (_e189 * 0.09))) * 2.4)) * metal::smoothstep(1.3, 0.9, _e200.y)) * (1.0 - metal::smoothstep(18.0, 33.0, _e207));
         metal::float3 _e212 = light_1;
         float _e213 = clear;
         float _e214 = a_6;
         metal::float3 _e216 = c_3;
         light_1 = _e212 + ((_e213 * _e214) * _e216);
         float _e219 = clear;
         float _e221 = a_6;
         clear = _e219 * (1.0 - _e221);
        }
       }
      }
     }
     float _e224 = t_1;
     float _e226 = t_1;
     metal::float4 _e232 = gl_FragCoord_1;
     int _e234 = i_6;
     float _e240 = hash2_(_e232.xy + metal::float2(static_cast<float>(_e234) * 7.0));
     t_1 = _e224 + ((0.15 + (_e226 * 0.04)) * (0.86 + (0.28 * _e240)));
    }
   }
  }
 }
 metal::float3 _e245 = light_1;
 metal::float3 _e246 = sky_1;
 float _e247 = clear;
 color_1 = _e245 + (_e246 * _e247);
 metal::float3 _e251 = color_1;
 metal::float3 _e257 = rd_5;
 metal::float3 _e258 = sun_5;
 return _e251 + ((metal::float3(1.0, 0.5, 0.2) * metal::pow(metal::max(0.0, metal::dot(_e257, _e258)), 30.0)) * 0.35);
}

float tongues(
 metal::float2 p_24,
 float seed,
 float speed_1,
 constant Scene& u
) {
 metal::float2 p_25 = {};
 float seed_1 = {};
 float speed_2 = {};
 metal::float2 q_2 = {};
 metal::float2 w_1 = {};
 float lift = {};
 metal::float2 z_1 = {};
 float n_11 = {};
 float strands = {};
 p_25 = p_24;
 seed_1 = seed;
 speed_2 = speed_1;
 metal::float2 _e13 = p_25;
 metal::float2 _e15 = p_25;
 Scene _e17 = u;
 float _e20 = speed_2;
 q_2 = metal::float2(_e13.x, _e15.y - (_e17.frame.z * _e20));
 metal::float2 _e25 = q_2;
 float _e30 = seed_1;
 float _e34 = fbm2_((_e25 * metal::float2(1.5, 0.9)) + metal::float2(_e30), 4);
 metal::float2 _e35 = q_2;
 float _e40 = seed_1;
 float _e47 = fbm2_(((_e35 * metal::float2(1.5, 0.9)) + metal::float2(_e40)) + metal::float2(7.7), 4);
 w_1 = metal::float2(_e34, _e47) - metal::float2(0.47);
 metal::float2 _e55 = p_25;
 lift = metal::smoothstep(0.0, 0.8, _e55.y);
 metal::float2 _e59 = p_25;
 metal::float2 _e61 = w_1;
 float _e65 = lift;
 metal::float2 _e70 = q_2;
 metal::float2 _e72 = w_1;
 z_1 = metal::float2(_e59.x + (_e61.x * (0.35 + (0.95 * _e65))), _e70.y + (_e72.y * 0.55));
 metal::float2 _e79 = z_1;
 float _e84 = seed_1;
 float _e90 = fbm2_((_e79 * metal::float2(2.9, 1.15)) + metal::float2(_e84 * 3.0), 6);
 n_11 = _e90;
 metal::float2 _e94 = z_1;
 float _e99 = seed_1;
 float _e108 = fbm2_(((_e94 * metal::float2(4.6, 1.3)) + metal::float2(_e99 * 5.0)) + metal::float2(3.0), 5);
 strands = 1.0 - metal::abs((2.0 * _e108) - 1.0);
 float _e115 = n_11;
 float _e118 = strands;
 return (_e115 * 0.7) + (_e118 * 0.42);
}

metal::float3 fire(
 metal::float2 uv_4,
 constant Scene& u
) {
 metal::float2 uv_5 = {};
 metal::float2 p_26 = {};
 metal::float3 sum_1 = metal::float3(0.0);
 int i_7 = 0;
 float f_2 = {};
 float z_2 = {};
 metal::float2 q_3 = {};
 float n_12 = {};
 float wide = {};
 float bed = {};
 float body_1 = {};
 float heat = {};
 float glowEdge = {};
 metal::float3 tone = {};
 metal::float3 color_2 = {};
 float smoke = {};
 int layer = 0;
 float s_4 = {};
 metal::float2 q_4 = {};
 metal::float2 id_1 = {};
 metal::float2 at = {};
 float on = {};
 metal::float2 off = {};
 float spark = {};
 uv_5 = uv_4;
 metal::float2 _e9 = uv_5;
 metal::float2 _e11 = uv_5;
 p_26 = metal::float2(_e9.x, _e11.y + 0.52);
 uint2 loop_bound_6 = uint2(4294967295u);
 bool loop_init_6 = true;
 while(true) {
  if (metal::all(loop_bound_6 == uint2(0u))) { break; }
  loop_bound_6 -= uint2(loop_bound_6.y == 0u, 1u);
  if (!loop_init_6) {
   int _e26 = i_7;
   i_7 = as_type<int>(as_type<uint>(_e26) + as_type<uint>(1));
  }
  loop_init_6 = false;
  int _e22 = i_7;
  if (!((_e22 < 4))) {
   break;
  }
  {
   int _e29 = i_7;
   f_2 = static_cast<float>(_e29);
   float _e33 = f_2;
   z_2 = 1.55 - (_e33 * 0.23);
   metal::float2 _e38 = p_26;
   float _e40 = z_2;
   float _e42 = f_2;
   metal::float2 _e48 = p_26;
   float _e50 = z_2;
   q_3 = metal::float2((_e38.x * _e40) + ((_e42 - 1.5) * 0.17), _e48.y * _e50);
   metal::float2 _e54 = q_3;
   float _e55 = f_2;
   float _e62 = f_2;
   float _e65 = tongues(_e54, (_e55 * 4.3) + 1.0, 0.85 + (0.16 * _e62), u);
   n_12 = _e65;
   float _e69 = f_2;
   wide = 0.62 + (0.13 * _e69);
   metal::float2 _e73 = q_3;
   float _e76 = wide;
   bed = metal::exp(-(metal::pow(metal::abs(_e73.x) / _e76, 3.2)));
   float _e83 = n_12;
   float _e86 = bed;
   metal::float2 _e92 = q_3;
   float _e96 = f_2;
   float _e102 = bed;
   body_1 = ((((_e83 * 1.55) + (_e86 * 0.62)) - 0.98) - (_e92.y * (0.92 + (0.1 * _e96)))) - ((1.0 - _e102) * 0.35);
   float _e108 = body_1;
   float _e113 = n_12;
   body_1 = _e108 - (0.16 + (0.3 * metal::smoothstep(0.62, 0.3, _e113)));
   float _e118 = body_1;
   heat = metal::clamp(_e118 * 1.35, 0.0, 1.35);
   float _e127 = heat;
   glowEdge = metal::smoothstep(0.0, 0.22, _e127);
   float _e136 = heat;
   float _e145 = heat;
   float _e155 = heat;
   tone = ((metal::float3(1.0, 0.115, 0.008) * metal::smoothstep(0.0, 0.35, _e136)) + (metal::float3(0.45, 0.3, 0.02) * metal::smoothstep(0.2, 1.0, _e145))) + (metal::float3(0.3, 0.42, 0.2) * metal::smoothstep(0.85, 1.35, _e155));
   metal::float3 _e160 = sum_1;
   float _e163 = glowEdge;
   metal::float3 _e167 = tone;
   float _e170 = heat;
   float _e176 = f_2;
   sum_1 = (_e160 * (1.0 - (0.45 * _e163))) + ((_e167 * (0.42 + (0.85 * _e170))) * (0.55 + (0.15 * _e176)));
  }
 }
 metal::float3 _e181 = sum_1;
 sum_1 = _e181 * 0.9;
 metal::float3 _e184 = sum_1;
 Scene _e187 = u;
 color_2 = _e184 * (0.95 + (0.22 * _e187.frame.w));
 metal::float2 _e194 = uv_5;
 Scene _e200 = u;
 float _e209 = fbm2_((_e194 * metal::float2(1.6, 1.1)) + metal::float2(0.0, -(_e200.frame.z) * 0.22), 5);
 smoke = _e209;
 metal::float3 _e211 = color_2;
 float _e216 = smoke;
 metal::float2 _e221 = uv_5;
 metal::float2 _e225 = uv_5;
 color_2 = _e211 + (((metal::float3(0.13, 0.034, 0.01) * _e216) * metal::smoothstep(0.8, -0.6, _e221.y)) * metal::exp(-(metal::abs(_e225.x)) * 0.9));
 uint2 loop_bound_7 = uint2(4294967295u);
 bool loop_init_7 = true;
 while(true) {
  if (metal::all(loop_bound_7 == uint2(0u))) { break; }
  loop_bound_7 -= uint2(loop_bound_7.y == 0u, 1u);
  if (!loop_init_7) {
   int _e240 = layer;
   layer = as_type<int>(as_type<uint>(_e240) + as_type<uint>(1));
  }
  loop_init_7 = false;
  int _e236 = layer;
  if (!((_e236 < 3))) {
   break;
  }
  {
   int _e244 = layer;
   s_4 = 5.0 + (static_cast<float>(_e244) * 4.0);
   metal::float2 _e250 = uv_5;
   float _e251 = s_4;
   q_4 = _e250 * _e251;
   metal::float2 _e255 = q_4;
   Scene _e257 = u;
   int _e261 = layer;
   q_4.y = _e255.y - (_e257.frame.z * (2.1 + (static_cast<float>(_e261) * 0.6)));
   metal::float2 _e269 = q_4;
   metal::float2 _e271 = q_4;
   int _e275 = layer;
   Scene _e280 = u;
   q_4.x = _e269.x + (metal::sin(((_e271.y * 0.55) + (static_cast<float>(_e275) * 2.0)) + (_e280.frame.z * 0.6)) * 0.6);
   metal::float2 _e290 = q_4;
   id_1 = metal::floor(_e290);
   metal::float2 _e293 = id_1;
   int _e294 = layer;
   metal::float2 _e300 = hash22_(_e293 + metal::float2(static_cast<float>(_e294) * 31.0));
   at = _e300;
   metal::float2 _e303 = id_1;
   float _e309 = hash2_((_e303 * 1.7) + metal::float2(4.0));
   on = metal::step(0.9, _e309);
   metal::float2 _e312 = q_4;
   metal::float2 _e318 = at;
   off = (metal::fract(_e312) - metal::float2(0.2)) - (0.6 * _e318);
   metal::float2 _e323 = off;
   off.y = _e323.y * 0.55;
   float _e327 = on;
   metal::float2 _e328 = off;
   metal::float2 _e329 = off;
   int _e335 = layer;
   Scene _e343 = u;
   metal::float2 _e348 = at;
   spark = (_e327 * metal::exp((-(metal::dot(_e328, _e329)) * 1700.0) / (1.0 + static_cast<float>(_e335)))) * (0.5 + (0.5 * metal::sin((_e343.frame.z * 17.0) + (_e348.x * 50.0))));
   metal::float3 _e358 = color_2;
   float _e363 = spark;
   metal::float2 _e370 = uv_5;
   metal::float2 _e376 = uv_5;
   color_2 = _e358 + ((((metal::float3(1.0, 0.45, 0.12) * _e363) * 3.2) * metal::smoothstep(0.75, -0.3, _e370.y)) * metal::smoothstep(1.3, 0.3, metal::abs(_e376.x)));
  }
 }
 metal::float3 _e382 = color_2;
 return _e382;
}

metal::float3 stars(
 metal::float2 p_27,
 constant Scene& u
) {
 metal::float2 p_28 = {};
 metal::float3 c_4 = metal::float3(0.0);
 int k_1 = 0;
 float s_5 = {};
 metal::float2 q_5 = {};
 metal::float2 id_2 = {};
 metal::float2 at_1 = {};
 float m = {};
 float bright = {};
 float twinkle = {};
 float d_3 = {};
 metal::float3 hue = {};
 p_28 = p_27;
 uint2 loop_bound_8 = uint2(4294967295u);
 bool loop_init_8 = true;
 while(true) {
  if (metal::all(loop_bound_8 == uint2(0u))) { break; }
  loop_bound_8 -= uint2(loop_bound_8.y == 0u, 1u);
  if (!loop_init_8) {
   int _e18 = k_1;
   k_1 = as_type<int>(as_type<uint>(_e18) + as_type<uint>(1));
  }
  loop_init_8 = false;
  int _e14 = k_1;
  if (!((_e14 < 3))) {
   break;
  }
  {
   int _e22 = k_1;
   s_5 = 38.0 + (static_cast<float>(_e22) * 46.0);
   metal::float2 _e28 = p_28;
   float _e29 = s_5;
   q_5 = _e28 * _e29;
   metal::float2 _e32 = q_5;
   id_2 = metal::floor(_e32);
   metal::float2 _e35 = id_2;
   int _e36 = k_1;
   metal::float2 _e42 = hash22_(_e35 + metal::float2(static_cast<float>(_e36) * 91.0));
   at_1 = _e42;
   metal::float2 _e44 = id_2;
   float _e50 = hash2_((_e44 * 1.31) + metal::float2(7.0));
   m = _e50;
   float _e52 = m;
   int _e54 = k_1;
   bright = metal::pow(_e52, 34.0 - (static_cast<float>(_e54) * 7.0)) * 1.5;
   Scene _e65 = u;
   metal::float2 _e70 = at_1;
   metal::float2 _e75 = at_1;
   twinkle = 0.75 + (0.25 * metal::sin((_e65.frame.z * (1.5 + (4.0 * _e70.x))) + (_e75.y * 60.0)));
   metal::float2 _e84 = q_5;
   metal::float2 _e90 = at_1;
   d_3 = metal::length((metal::fract(_e84) - metal::float2(0.15)) - (0.7 * _e90));
   metal::float2 _e103 = at_1;
   hue = metal::mix(metal::float3(1.0, 0.78, 0.6), metal::float3(0.65, 0.8, 1.0), metal::float3(_e103.y));
   metal::float3 _e108 = c_4;
   metal::float3 _e109 = hue;
   float _e110 = bright;
   float _e112 = twinkle;
   float _e114 = d_3;
   float _e116 = d_3;
   float _e123 = d_3;
   c_4 = _e108 + (((_e109 * _e110) * _e112) * ((metal::exp((-(_e114) * _e116) * 420.0) * 2.6) + (metal::exp(-(_e123) * 16.0) * 0.12)));
  }
 }
 metal::float3 _e133 = c_4;
 return _e133;
}

metal::float3 nightSky(
 metal::float2 uv_6,
 constant Scene& u
) {
 metal::float2 uv_7 = {};
 metal::float3 c_5 = {};
 metal::float2 g = {};
 float band = {};
 float dust = {};
 float lanes = {};
 float grainy = {};
 metal::float2 m_1 = {};
 float r_1 = {};
 metal::float3 n_13 = {};
 float maria = {};
 float pits = 0.0;
 int k_2 = 0;
 float s_6 = {};
 metal::float2 q_6 = {};
 metal::float2 id_3 = {};
 float d_4 = {};
 float rad = {};
 float light_2 = {};
 uv_7 = uv_6;
 metal::float2 _e20 = uv_7;
 c_5 = metal::mix(metal::float3(0.03, 0.045, 0.085), metal::float3(0.004, 0.007, 0.02), metal::float3(metal::smoothstep(-0.05, 0.55, _e20.y)));
 metal::float2 _e26 = uv_7;
 metal::float2 _e34 = turn(_e26 + metal::float2(0.1, -0.25), -0.62);
 g = _e34;
 metal::float2 _e37 = g;
 Scene _e39 = u;
 g.x = _e37.x + (_e39.frame.z * 0.0016);
 metal::float2 _e45 = g;
 metal::float2 _e50 = g;
 float _e54 = fbm2_(_e50 * 2.2, 3);
 float _e59 = sq((_e45.y * 4.4) + (0.35 * (_e54 - 0.5)));
 band = metal::exp(-(_e59));
 metal::float2 _e63 = g;
 float _e72 = fbm2_((_e63 * metal::float2(3.2, 5.0)) + metal::float2(3.0), 6);
 dust = _e72;
 metal::float2 _e76 = g;
 float _e85 = fbm2_((_e76 * metal::float2(4.0, 9.0)) + metal::float2(21.0), 5);
 lanes = metal::smoothstep(0.42, 0.68, _e85);
 metal::float2 _e90 = g;
 float _e93 = noise2_(_e90 * 160.0);
 metal::float2 _e95 = g;
 float _e101 = noise2_((_e95 * 90.0) + metal::float2(5.0));
 grainy = 0.55 + ((0.9 * _e93) * _e101);
 metal::float3 _e105 = c_5;
 float _e106 = band;
 float _e111 = dust;
 float _e113 = dust;
 float _e121 = dust;
 float _e123 = dust;
 float _e125 = dust;
 float _e131 = grainy;
 float _e135 = lanes;
 c_5 = _e105 + (((_e106 * ((((metal::float3(0.05, 0.052, 0.08) * _e111) * _e113) * 1.7) + ((((metal::float3(0.075, 0.045, 0.035) * _e121) * _e123) * _e125) * 2.4))) * _e131) * (1.0 - (0.9 * _e135)));
 metal::float3 _e140 = c_5;
 metal::float2 _e141 = uv_7;
 Scene _e142 = u;
 metal::float3 _e149 = stars(_e141 + metal::float2(_e142.frame.z * 0.0012), u);
 float _e152 = band;
 float _e158 = lanes;
 float _e160 = band;
 c_5 = _e140 + ((_e149 * (0.5 + (1.1 * _e152))) * (1.0 - ((0.6 * _e158) * _e160)));
 metal::float2 _e165 = uv_7;
 m_1 = (_e165 - metal::float2(0.52, 0.3)) / metal::float2(0.062);
 metal::float2 _e174 = m_1;
 r_1 = metal::length(_e174);
 float _e177 = r_1;
 if (_e177 < 1.0) {
  {
   metal::float2 _e180 = m_1;
   float _e182 = r_1;
   float _e183 = r_1;
   n_13 = metal::float3(_e180.x, _e180.y, metal::sqrt(1.0 - (_e182 * _e183)));
   metal::float2 _e191 = m_1;
   float _e198 = fbm2_((_e191 * 1.7) + metal::float2(4.0), 5);
   maria = _e198;
   uint2 loop_bound_9 = uint2(4294967295u);
   bool loop_init_9 = true;
   while(true) {
    if (metal::all(loop_bound_9 == uint2(0u))) { break; }
    loop_bound_9 -= uint2(loop_bound_9.y == 0u, 1u);
    if (!loop_init_9) {
     int _e208 = k_2;
     k_2 = as_type<int>(as_type<uint>(_e208) + as_type<uint>(1));
    }
    loop_init_9 = false;
    int _e204 = k_2;
    if (!((_e204 < 3))) {
     break;
    }
    {
     int _e212 = k_2;
     s_6 = 3.0 + (static_cast<float>(_e212) * 3.4);
     metal::float2 _e218 = m_1;
     float _e219 = s_6;
     int _e221 = k_2;
     q_6 = (_e218 * _e219) + metal::float2(static_cast<float>(_e221) * 7.0);
     metal::float2 _e228 = q_6;
     id_3 = metal::floor(_e228);
     metal::float2 _e231 = q_6;
     metal::float2 _e237 = id_3;
     metal::float2 _e238 = hash22_(_e237);
     d_4 = metal::length((metal::fract(_e231) - metal::float2(0.3)) - (0.4 * _e238));
     metal::float2 _e245 = id_3;
     float _e249 = hash2_(_e245 + metal::float2(3.0));
     rad = 0.12 + (0.2 * _e249);
     float _e253 = pits;
     float _e254 = rad;
     float _e255 = rad;
     float _e258 = d_4;
     float _e265 = d_4;
     float _e266 = rad;
     pits = _e253 + ((metal::smoothstep(_e254, _e255 * 0.5, _e258) * -0.045) + (metal::smoothstep(0.09, 0.0, metal::abs(_e265 - _e266)) * 0.045));
    }
   }
   metal::float3 _e275 = n_13;
   light_2 = metal::max(0.0, metal::dot(_e275, metal::float3(-0.57109153, 0.25958708, 0.7787612)));
   float _e297 = maria;
   float _e301 = pits;
   float _e304 = light_2;
   c_5 = ((metal::float3(1.0, 0.96, 0.88) * ((0.62 - (0.42 * metal::smoothstep(0.38, 0.62, _e297))) + _e301)) * metal::pow(_e304, 0.7)) * 2.3;
  }
 }
 metal::float3 _e310 = c_5;
 float _e316 = r_1;
 float _e327 = r_1;
 c_5 = _e310 + (metal::float3(0.32, 0.38, 0.52) * ((metal::exp(-(metal::max(0.0, _e316 - 1.0)) * 0.8) * 0.22) + (metal::exp(-(metal::max(0.0, _e327 - 1.0)) * 0.16) * 0.07)));
 metal::float3 _e340 = c_5;
 return _e340;
}

float ridge(
 float x_3,
 float seed_2
) {
 float x_4 = {};
 float seed_3 = {};
 float h_1 = 0.0;
 float a_7 = 0.5;
 float p_29 = {};
 int i_8 = 0;
 x_4 = x_3;
 seed_3 = seed_2;
 float _e15 = x_4;
 float _e16 = seed_3;
 p_29 = _e15 + (_e16 * 13.7);
 uint2 loop_bound_10 = uint2(4294967295u);
 bool loop_init_10 = true;
 while(true) {
  if (metal::all(loop_bound_10 == uint2(0u))) { break; }
  loop_bound_10 -= uint2(loop_bound_10.y == 0u, 1u);
  if (!loop_init_10) {
   int _e27 = i_8;
   i_8 = as_type<int>(as_type<uint>(_e27) + as_type<uint>(1));
  }
  loop_init_10 = false;
  int _e23 = i_8;
  if (!((_e23 < 7))) {
   break;
  }
  {
   float _e30 = h_1;
   float _e31 = a_7;
   float _e34 = p_29;
   float _e35 = seed_3;
   float _e39 = noise2_(metal::float2(_e34, _e35 * 3.1));
   h_1 = _e30 + (_e31 * (1.0 - metal::abs((2.0 * _e39) - 1.0)));
   float _e47 = p_29;
   p_29 = (_e47 * 2.07) + 5.3;
   float _e52 = a_7;
   a_7 = _e52 * 0.46;
  }
 }
 float _e55 = h_1;
 return _e55;
}

metal::float3 nightLand(
 metal::float2 uv_8,
 constant Scene& u
) {
 metal::float2 uv_9 = {};
 metal::float3 c_6 = {};
 metal::float3 air = metal::float3(0.045, 0.062, 0.105);
 int k_3 = 0;
 float f_3 = {};
 float base_3 = {};
 float h_2 = {};
 float a_8 = {};
 float deep = {};
 float g_1 = {};
 float face = {};
 metal::float3 rock = {};
 uv_9 = uv_8;
 metal::float2 _e9 = uv_9;
 metal::float3 _e10 = nightSky(_e9, u);
 c_6 = _e10;
 uint2 loop_bound_11 = uint2(4294967295u);
 bool loop_init_11 = true;
 while(true) {
  if (metal::all(loop_bound_11 == uint2(0u))) { break; }
  loop_bound_11 -= uint2(loop_bound_11.y == 0u, 1u);
  if (!loop_init_11) {
   int _e23 = k_3;
   k_3 = as_type<int>(as_type<uint>(_e23) + as_type<uint>(1));
  }
  loop_init_11 = false;
  int _e19 = k_3;
  if (!((_e19 < 4))) {
   break;
  }
  {
   int _e26 = k_3;
   f_3 = static_cast<float>(_e26);
   float _e31 = f_3;
   base_3 = -0.045 - (_e31 * 0.028);
   float _e36 = base_3;
   float _e38 = f_3;
   metal::float2 _e42 = uv_9;
   float _e45 = f_3;
   float _e50 = f_3;
   float _e54 = f_3;
   float _e57 = ridge((_e42.x * (0.85 + (_e45 * 0.5))) + (_e50 * 3.0), _e54 + 1.0);
   h_2 = _e36 + ((0.3 - (_e38 * 0.055)) * (_e57 - 0.46));
   float _e66 = h_2;
   metal::float2 _e67 = uv_9;
   a_8 = metal::smoothstep(-0.0015, 0.0015, _e66 - _e67.y);
   float _e72 = h_2;
   metal::float2 _e73 = uv_9;
   deep = _e72 - _e73.y;
   metal::float2 _e77 = uv_9;
   float _e81 = f_3;
   metal::float2 _e85 = uv_9;
   float _e91 = fbm2_(metal::float2((_e77.x * 9.0) + (_e81 * 5.0), _e85.y * 15.0), 5);
   g_1 = _e91;
   float _e95 = g_1;
   float _e99 = deep;
   face = metal::smoothstep(0.45, 0.75, _e95) * metal::smoothstep(0.13, 0.0, _e99);
   metal::float3 _e103 = air;
   float _e109 = f_3;
   float _e119 = face;
   float _e123 = f_3;
   rock = metal::mix(_e103, metal::float3(0.006, 0.009, 0.016), metal::float3(0.3 + (_e109 * 0.21))) + ((metal::float3(0.1, 0.12, 0.17) * _e119) * (0.42 - (0.09 * _e123)));
   metal::float3 _e129 = rock;
   metal::float3 _e130 = air;
   float _e135 = deep;
   float _e139 = f_3;
   rock = _e129 + (((_e130 * 0.55) * metal::smoothstep(0.03, 0.17, _e135)) * (1.0 - (_e139 * 0.2)));
   metal::float3 _e145 = c_6;
   metal::float3 _e146 = rock;
   float _e147 = a_8;
   c_6 = metal::mix(_e145, _e146, metal::float3(_e147));
  }
 }
 metal::float3 _e150 = c_6;
 return _e150;
}

metal::float3 night(
 metal::float2 uv_10,
 constant Scene& u
) {
 metal::float2 uv_11 = {};
 float shore = -0.2;
 float d_5 = {};
 float far_1 = {};
 metal::float2 w_2 = {};
 float ripple = {};
 metal::float2 m_2 = {};
 metal::float3 c_7 = {};
 uv_11 = uv_10;
 metal::float2 _e12 = uv_11;
 float _e14 = shore;
 if (_e12.y > _e14) {
  metal::float2 _e16 = uv_11;
  metal::float3 _e17 = nightLand(_e16, u);
  return _e17;
 }
 float _e18 = shore;
 metal::float2 _e19 = uv_11;
 d_5 = _e18 - _e19.y;
 float _e24 = d_5;
 far_1 = 0.045 / (_e24 + 0.02);
 metal::float2 _e29 = uv_11;
 float _e31 = far_1;
 float _e35 = far_1;
 w_2 = metal::float2((_e29.x * _e31) * 9.0, _e35 * 26.0);
 metal::float2 _e40 = w_2;
 Scene _e45 = u;
 Scene _e50 = u;
 float _e57 = noise2_((_e40 * metal::float2(2.0, 1.2)) + metal::float2(_e45.frame.z * 0.3, _e50.frame.z * 0.9));
 metal::float2 _e59 = w_2;
 Scene _e64 = u;
 Scene _e69 = u;
 float _e76 = noise2_((_e59 * metal::float2(5.0, 2.3)) - metal::float2(_e64.frame.z * 0.2, _e69.frame.z * 1.3));
 ripple = (_e57 + (0.5 * _e76)) - 0.75;
 metal::float2 _e82 = uv_11;
 float _e84 = ripple;
 float _e85 = d_5;
 float _e91 = shore;
 metal::float2 _e93 = uv_11;
 float _e96 = ripple;
 float _e97 = d_5;
 m_2 = metal::float2(_e82.x + ((_e84 * _e85) * 0.1), (((2.0 * _e91) - _e93.y) + ((_e96 * _e97) * 0.42)) + 0.004);
 metal::float2 _e106 = m_2;
 metal::float3 _e107 = nightLand(_e106, u);
 float _e112 = d_5;
 c_7 = _e107 * metal::mix(0.72, 0.34, metal::smoothstep(0.0, 0.32, _e112));
 metal::float3 _e117 = c_7;
 metal::float2 _e122 = uv_11;
 float _e128 = sq((_e122.x - 0.52) * 7.0);
 float _e134 = ripple;
 c_7 = _e117 + (((metal::float3(0.5, 0.56, 0.68) * metal::exp(-(_e128))) * metal::smoothstep(0.25, 0.7, _e134 + 0.35)) * 0.22);
 metal::float3 _e142 = c_7;
 float _e149 = d_5;
 c_7 = _e142 + (metal::float3(0.05, 0.065, 0.1) * metal::smoothstep(0.03, 0.0, _e149));
 metal::float3 _e153 = c_7;
 return _e153;
}

float disc(
 metal::float2 p_30,
 float r_2
) {
 metal::float2 p_31 = {};
 float r_3 = {};
 float d_6 = {};
 p_31 = p_30;
 r_3 = r_2;
 metal::float2 _e11 = p_31;
 d_6 = metal::length(_e11);
 float _e14 = r_3;
 float _e15 = r_3;
 float _e18 = d_6;
 float _e22 = r_3;
 float _e25 = r_3;
 float _e26 = d_6;
 return metal::smoothstep(_e14, _e15 * 0.86, _e18) * (0.72 + (0.5 * metal::smoothstep(_e22 * 0.55, _e25, _e26)));
}

metal::float3 lampHue(
 float h_3
) {
 float h_4 = {};
 h_4 = h_3;
 float _e9 = h_4;
 if (_e9 < 0.42) {
  return metal::float3(1.0, 0.55, 0.2);
 }
 float _e16 = h_4;
 if (_e16 < 0.62) {
  return metal::float3(1.0, 0.82, 0.58);
 }
 float _e23 = h_4;
 if (_e23 < 0.76) {
  return metal::float3(1.0, 0.16, 0.12);
 }
 float _e30 = h_4;
 if (_e30 < 0.86) {
  return metal::float3(0.25, 0.75, 1.0);
 }
 float _e37 = h_4;
 if (_e37 < 0.93) {
  return metal::float3(0.95, 0.25, 0.75);
 }
 return metal::float3(0.25, 1.0, 0.55);
}

int naga_mod(int lhs, int rhs) {
 int divisor = metal::select(rhs, 1, (lhs == (-2147483647 - 1) & rhs == -1) | (rhs == 0));
 return lhs - (lhs / divisor) * divisor;
}

int naga_div(int lhs, int rhs) {
 return lhs / metal::select(rhs, 1, (lhs == (-2147483647 - 1) & rhs == -1) | (rhs == 0));
}

metal::float3 bokeh(
 metal::float2 uv_12,
 float size,
 constant Scene& u
) {
 metal::float2 uv_13 = {};
 float size_1 = {};
 metal::float3 c_8 = {};
 int k_4 = 0;
 float s_7 = {};
 metal::float2 slide = {};
 metal::float2 id_4 = {};
 int j = {};
 metal::float2 cell = {};
 metal::float2 h_5 = {};
 float on_1 = {};
 metal::float2 at_2 = {};
 float height = {};
 float glimmer = {};
 metal::float3 hue_1 = {};
 uv_13 = uv_12;
 size_1 = size;
 metal::float2 _e22 = uv_13;
 c_8 = metal::mix(metal::float3(0.01, 0.014, 0.026), metal::float3(0.04, 0.026, 0.024), metal::float3(metal::smoothstep(0.45, -0.35, _e22.y)));
 uint2 loop_bound_12 = uint2(4294967295u);
 bool loop_init_12 = true;
 while(true) {
  if (metal::all(loop_bound_12 == uint2(0u))) { break; }
  loop_bound_12 -= uint2(loop_bound_12.y == 0u, 1u);
  if (!loop_init_12) {
   int _e34 = k_4;
   k_4 = as_type<int>(as_type<uint>(_e34) + as_type<uint>(1));
  }
  loop_init_12 = false;
  int _e30 = k_4;
  if (!((_e30 < 3))) {
   break;
  }
  {
   int _e38 = k_4;
   s_7 = 3.0 + (static_cast<float>(_e38) * 1.7);
   int _e44 = k_4;
   Scene _e48 = u;
   int _e54 = k_4;
   int _e59 = k_4;
   slide = metal::float2((static_cast<float>(_e44) * 5.3) + ((_e48.frame.z * 0.01) * (1.0 + static_cast<float>(_e54))), static_cast<float>(_e59) * 2.7);
   metal::float2 _e65 = uv_13;
   float _e66 = s_7;
   metal::float2 _e68 = slide;
   id_4 = metal::floor((_e65 * _e66) + _e68);
   j = 0;
   uint2 loop_bound_13 = uint2(4294967295u);
   bool loop_init_13 = true;
   while(true) {
    if (metal::all(loop_bound_13 == uint2(0u))) { break; }
    loop_bound_13 -= uint2(loop_bound_13.y == 0u, 1u);
    if (!loop_init_13) {
     int _e78 = j;
     j = as_type<int>(as_type<uint>(_e78) + as_type<uint>(1));
    }
    loop_init_13 = false;
    int _e74 = j;
    if (!((_e74 < 9))) {
     break;
    }
    {
     metal::float2 _e81 = id_4;
     int _e82 = j;
     int _e88 = j;
     cell = _e81 + metal::float2(static_cast<float>(naga_mod(_e82, 3)) - 1.0, static_cast<float>(naga_div(_e88, 3)) - 1.0);
     metal::float2 _e97 = cell;
     int _e98 = k_4;
     metal::float2 _e104 = hash22_(_e97 + metal::float2(static_cast<float>(_e98) * 17.0));
     h_5 = _e104;
     metal::float2 _e107 = cell;
     int _e110 = k_4;
     float _e114 = hash2_((_e107 * 1.9) + metal::float2(static_cast<float>(_e110)));
     on_1 = metal::step(0.6, _e114);
     metal::float2 _e117 = cell;
     metal::float2 _e122 = h_5;
     metal::float2 _e125 = slide;
     float _e127 = s_7;
     at_2 = (((_e117 + metal::float2(0.15)) + (0.7 * _e122)) - _e125) / metal::float2(_e127);
     metal::float2 _e131 = at_2;
     float _e137 = sq((_e131.y + 0.1) * 3.6);
     height = metal::exp(-(_e137));
     Scene _e143 = u;
     metal::float2 _e148 = h_5;
     metal::float2 _e153 = h_5;
     glimmer = 0.8 + (0.2 * metal::sin((_e143.frame.z * (0.6 + (2.0 * _e148.x))) + (_e153.y * 40.0)));
     metal::float2 _e162 = cell;
     float _e166 = hash2_(_e162 + metal::float2(5.0));
     metal::float3 _e167 = lampHue(_e166);
     hue_1 = _e167;
     metal::float3 _e169 = c_8;
     metal::float3 _e170 = hue_1;
     metal::float3 _e171 = hue_1;
     metal::float2 _e173 = uv_13;
     metal::float2 _e174 = at_2;
     float _e176 = size_1;
     metal::float2 _e179 = h_5;
     float _e184 = disc(_e173 - _e174, _e176 * (0.55 + (0.75 * _e179.y)));
     float _e186 = on_1;
     float _e188 = height;
     float _e190 = glimmer;
     metal::float2 _e194 = h_5;
     metal::float2 _e197 = h_5;
     c_8 = _e169 + ((((((_e170 * _e171) * _e184) * _e186) * _e188) * _e190) * (0.1 + ((0.55 * _e194.x) * _e197.x)));
    }
   }
  }
 }
 metal::float3 _e203 = c_8;
 return _e203;
}

metal::float3 glass(
 metal::float2 uv_14,
 float s_8,
 float seed_4,
 constant Scene& u
) {
 metal::float2 uv_15 = {};
 float s_9 = {};
 float seed_5 = {};
 metal::float2 grid = {};
 metal::float2 q_7 = {};
 float col = {};
 metal::float2 id_5 = {};
 metal::float2 f_4 = {};
 float h_6 = {};
 float on_2 = {};
 float life = {};
 float y_1 = {};
 float x_5 = {};
 metal::float2 d_7 = {};
 float size_2 = {};
 metal::float2 e_1 = {};
 float local_2 = {};
 float drop_1 = {};
 float below = {};
 float trail = {};
 float step = {};
 float cellY = {};
 metal::float2 b_1 = {};
 float bead = {};
 metal::float2 bend = {};
 uv_15 = uv_14;
 s_9 = s_8;
 seed_5 = seed_4;
 float _e13 = s_9;
 float _e16 = s_9;
 grid = metal::float2(_e13 * 1.5, _e16 * 0.62);
 metal::float2 _e21 = uv_15;
 metal::float2 _e22 = grid;
 q_7 = _e21 * _e22;
 metal::float2 _e25 = q_7;
 col = metal::floor(_e25.x);
 metal::float2 _e30 = q_7;
 Scene _e32 = u;
 float _e37 = col;
 float _e38 = seed_5;
 float _e40 = hash1_(_e37 + _e38);
 float _e44 = col;
 float _e47 = seed_5;
 float _e49 = hash1_((_e44 * 3.7) + _e47);
 q_7.y = _e30.y + ((_e32.frame.z * (0.05 + (0.09 * _e40))) + (_e49 * 10.0));
 float _e54 = col;
 metal::float2 _e55 = q_7;
 id_5 = metal::float2(_e54, metal::floor(_e55.y));
 metal::float2 _e60 = q_7;
 f_4 = metal::fract(_e60);
 metal::float2 _e63 = id_5;
 float _e64 = seed_5;
 float _e67 = hash2_(_e63 + metal::float2(_e64));
 h_6 = _e67;
 float _e70 = h_6;
 on_2 = metal::step(0.45, _e70);
 Scene _e73 = u;
 float _e78 = h_6;
 float _e82 = h_6;
 life = metal::fract((_e73.frame.z * (0.07 + (0.06 * _e78))) + (_e82 * 7.0));
 float _e92 = life;
 float _e97 = life;
 y_1 = (0.84 - (0.7 * metal::smoothstep(0.5, 1.0, _e92))) - (0.03 * metal::sin(_e97 * 11.0));
 float _e105 = h_6;
 metal::float2 _e111 = uv_15;
 float _e115 = h_6;
 metal::float2 _e123 = uv_15;
 float _e127 = h_6;
 x_5 = ((0.5 + ((_e105 - 0.72) * 0.9)) + (metal::sin((_e111.y * 21.0) + (_e115 * 40.0)) * 0.05)) + (metal::sin((_e123.y * 57.0) + (_e127 * 9.0)) * 0.018);
 metal::float2 _e136 = f_4;
 float _e137 = x_5;
 float _e138 = y_1;
 metal::float2 _e141 = grid;
 d_7 = (_e136 - metal::float2(_e137, _e138)) / _e141;
 metal::float2 _e146 = id_5;
 float _e150 = hash2_(_e146 + metal::float2(4.0));
 float _e155 = s_9;
 size_2 = ((0.0085 + (0.0075 * _e150)) * 7.0) / _e155;
 metal::float2 _e158 = d_7;
 float _e159 = size_2;
 e_1 = _e158 / metal::float2(_e159);
 metal::float2 _e164 = e_1;
 metal::float2 _e166 = e_1;
 if (_e166.y > 0.0) {
  local_2 = 0.62;
 } else {
  local_2 = 1.0;
 }
 float _e173 = local_2;
 e_1.y = _e164.y * _e173;
 metal::float2 _e176 = e_1;
 metal::float2 _e180 = e_1;
 float _e184 = h_6;
 e_1.x = _e176.x * (1.0 + (0.1 * metal::sin((_e180.y * 3.0) + (_e184 * 9.0))));
 metal::float2 _e194 = e_1;
 drop_1 = metal::smoothstep(1.0, 0.8, metal::length(_e194));
 float _e199 = size_2;
 metal::float2 _e200 = d_7;
 metal::float2 _e205 = d_7;
 metal::float2 _e209 = f_4;
 below = (metal::smoothstep(0.0, _e199, _e200.y) * metal::smoothstep(0.3, 0.02, _e205.y)) * metal::step(_e209.y, 0.985);
 float _e215 = size_2;
 float _e218 = size_2;
 metal::float2 _e221 = d_7;
 float _e225 = below;
 trail = metal::smoothstep(_e215 * 0.62, _e218 * 0.35, metal::abs(_e221.x)) * _e225;
 float _e228 = size_2;
 step = _e228 * 2.7;
 metal::float2 _e232 = uv_15;
 float _e234 = step;
 cellY = metal::floor(_e232.y / _e234);
 metal::float2 _e238 = d_7;
 float _e240 = cellY;
 float _e241 = h_6;
 float _e245 = hash1_(_e240 + (_e241 * 50.0));
 float _e248 = size_2;
 metal::float2 _e253 = uv_15;
 float _e255 = step;
 float _e260 = step;
 float _e263 = size_2;
 float _e266 = cellY;
 float _e269 = h_6;
 float _e271 = hash1_((_e266 * 1.3) + _e269);
 b_1 = metal::float2(_e238.x + (((_e245 - 0.5) * _e248) * 0.6), (metal::fract(_e253.y / _e255) - 0.5) * _e260) / metal::float2(_e263 * (0.22 + (0.32 * _e271)));
 metal::float2 _e280 = b_1;
 float _e283 = below;
 bead = metal::smoothstep(1.0, 0.72, metal::length(_e280)) * _e283;
 metal::float2 _e286 = e_1;
 float _e287 = drop_1;
 metal::float2 _e289 = b_1;
 float _e290 = bead;
 float _e293 = drop_1;
 float _e297 = on_2;
 bend = ((_e286 * _e287) + ((_e289 * _e290) * (1.0 - _e293))) * _e297;
 metal::float2 _e300 = bend;
 float _e301 = drop_1;
 float _e302 = trail;
 float _e305 = bead;
 float _e308 = on_2;
 return metal::float3(_e300.x, _e300.y, metal::max(_e301, metal::max(_e302 * 0.75, _e305)) * _e308);
}

metal::float3 mist(
 metal::float2 uv_16,
 float s_10,
 constant Scene& u
) {
 metal::float2 uv_17 = {};
 float s_11 = {};
 metal::float2 q_8 = {};
 metal::float2 id_6 = {};
 metal::float2 h_7 = {};
 float life_1 = {};
 float r_4 = {};
 metal::float2 d_8 = {};
 float a_9 = {};
 uv_17 = uv_16;
 s_11 = s_10;
 metal::float2 _e11 = uv_17;
 float _e12 = s_11;
 q_8 = _e11 * _e12;
 metal::float2 _e15 = q_8;
 id_6 = metal::floor(_e15);
 metal::float2 _e18 = id_6;
 metal::float2 _e19 = hash22_(_e18);
 h_7 = _e19;
 Scene _e21 = u;
 metal::float2 _e26 = h_7;
 life_1 = metal::fract((_e21.frame.z * 0.03) + (_e26.x * 9.0));
 metal::float2 _e35 = h_7;
 metal::float2 _e38 = h_7;
 float _e44 = life_1;
 float _e49 = life_1;
 r_4 = ((0.07 + ((0.19 * _e35.y) * _e38.y)) * metal::smoothstep(0.0, 0.15, _e44)) * metal::smoothstep(1.0, 0.8, _e49);
 metal::float2 _e53 = q_8;
 metal::float2 _e59 = h_7;
 float _e63 = r_4;
 d_8 = ((metal::fract(_e53) - metal::float2(0.28)) - (0.44 * _e59)) / metal::float2(metal::max(0.001, _e63));
 metal::float2 _e69 = d_8;
 metal::float2 _e73 = d_8;
 metal::float2 _e77 = h_7;
 d_8.x = _e69.x * (1.0 + (0.22 * metal::sin((_e73.y * 2.0) + (_e77.x * 20.0))));
 metal::float2 _e88 = d_8;
 metal::float2 _e92 = id_6;
 float _e96 = hash2_(_e92 + metal::float2(8.0));
 a_9 = metal::smoothstep(1.0, 0.75, metal::length(_e88)) * metal::step(0.4, _e96);
 metal::float2 _e100 = d_8;
 float _e101 = a_9;
 metal::float2 _e102 = _e100 * _e101;
 float _e103 = a_9;
 return metal::float3(_e102.x, _e102.y, _e103);
}

metal::float3 rain(
 metal::float2 uv_18,
 constant Scene& u
) {
 metal::float2 uv_19 = {};
 metal::float3 a_10 = {};
 metal::float3 b_2 = {};
 metal::float3 m_3 = {};
 metal::float3 m2_ = {};
 metal::float3 m3_ = {};
 metal::float3 g_2 = {};
 metal::float3 fog = {};
 metal::float3 seen = {};
 float r_5 = {};
 metal::float3 c_9 = {};
 float far_2 = {};
 uv_19 = uv_18;
 metal::float2 _e9 = uv_19;
 metal::float3 _e12 = glass(_e9, 4.6, 1.0, u);
 a_10 = _e12;
 metal::float2 _e14 = uv_19;
 metal::float3 _e21 = glass(_e14 + metal::float2(0.37, 0.11), 7.5, 5.0, u);
 b_2 = _e21;
 metal::float2 _e23 = uv_19;
 metal::float3 _e25 = mist(_e23, 21.0, u);
 m_3 = _e25;
 metal::float2 _e27 = uv_19;
 metal::float3 _e32 = mist(_e27 + metal::float2(0.31), 39.0, u);
 m2_ = _e32;
 metal::float2 _e34 = uv_19;
 metal::float3 _e39 = mist(_e34 + metal::float2(0.77), 66.0, u);
 m3_ = _e39;
 metal::float3 _e41 = a_10;
 g_2 = _e41;
 metal::float3 _e43 = b_2;
 metal::float3 _e45 = g_2;
 if (_e43.z > _e45.z) {
  metal::float3 _e48 = b_2;
  g_2 = _e48;
 }
 metal::float3 _e49 = m_3;
 metal::float3 _e51 = g_2;
 if (_e49.z > _e51.z) {
  metal::float3 _e54 = m_3;
  g_2 = _e54;
 }
 metal::float3 _e55 = m2_;
 metal::float3 _e57 = g_2;
 if (_e55.z > _e57.z) {
  metal::float3 _e60 = m2_;
  g_2 = _e60;
 }
 metal::float3 _e61 = m3_;
 metal::float3 _e63 = g_2;
 if (_e61.z > _e63.z) {
  metal::float3 _e66 = m3_;
  g_2 = _e66;
 }
 metal::float2 _e67 = uv_19;
 metal::float3 _e69 = bokeh(_e67, 0.092, u);
 metal::float2 _e78 = uv_19;
 float _e85 = fbm2_((_e78 * 2.0) + metal::float2(3.0), 4);
 fog = (_e69 * 0.8) + (metal::float3(0.02, 0.021, 0.027) * (0.6 + (0.8 * _e85)));
 metal::float2 _e91 = uv_19;
 metal::float3 _e94 = g_2;
 metal::float3 _e102 = bokeh((_e91 * 0.35) - (_e94.xy * metal::float2(0.34, 0.3)), 0.04, u);
 seen = (_e102 * 1.9) + metal::float3(0.012, 0.014, 0.02);
 metal::float3 _e111 = g_2;
 r_5 = metal::length(_e111.xy);
 metal::float3 _e115 = seen;
 float _e120 = r_5;
 seen = _e115 * (1.0 - (0.8 * metal::smoothstep(0.55, 1.0, _e120)));
 metal::float3 _e125 = fog;
 metal::float3 _e126 = seen;
 metal::float3 _e127 = g_2;
 c_9 = metal::mix(_e125, _e126, metal::float3(_e127.z * 0.95));
 metal::float3 _e134 = c_9;
 metal::float3 _e141 = g_2;
 metal::float3 _e151 = g_2;
 float _e157 = r_5;
 c_9 = _e134 + ((((metal::float3(0.8, 0.88, 1.0) * metal::smoothstep(0.3, 0.05, metal::length(_e141.xy - metal::float2(-0.38, 0.44)))) * _e151.z) * 0.42) * metal::step(0.02, _e157));
 metal::float3 _e161 = c_9;
 float _e168 = r_5;
 metal::float3 _e174 = g_2;
 metal::float3 _e178 = g_2;
 c_9 = _e161 + ((((metal::float3(0.2, 0.17, 0.15) * metal::smoothstep(0.55, 0.95, _e168)) * metal::smoothstep(0.0, -0.9, _e174.y)) * _e178.z) * 0.35);
 metal::float2 _e184 = uv_19;
 metal::float2 _e188 = uv_19;
 metal::float2 _e193 = uv_19;
 Scene _e197 = u;
 float _e204 = noise2_(metal::float2((_e184.x * 190.0) + (_e188.y * 16.0), (_e193.y * 4.0) + (_e197.frame.z * 14.0)));
 far_2 = _e204;
 metal::float3 _e206 = c_9;
 float _e213 = far_2;
 c_9 = _e206 + ((metal::float3(0.07, 0.08, 0.1) * metal::smoothstep(0.84, 1.0, _e213)) * 0.22);
 metal::float3 _e219 = c_9;
 return _e219;
}

metal::float3 cityAhead(
 metal::float2 uv_20,
 float smear,
 constant Scene& u
) {
 metal::float2 uv_21 = {};
 float smear_1 = {};
 metal::float3 c_10 = {};
 int k_5 = 0;
 float f_5 = {};
 float s_12 = {};
 float x_6 = {};
 float id_7 = {};
 float fx = {};
 float open = {};
 float tall = {};
 float a_11 = {};
 metal::float3 wall = {};
 float fine = {};
 metal::float2 win = {};
 metal::float2 wid = {};
 metal::float2 wf = {};
 float pane = {};
 float lively = {};
 float on_3 = {};
 metal::float3 glow = {};
 float zoom = {};
 int i_9 = 0;
 float f_6 = {};
 float z_3 = {};
 float near = {};
 float fade = {};
 int side = {};
 float sg = {};
 metal::float2 lamp = {};
 float r_6 = {};
 metal::float2 d_9 = {};
 float post = {};
 int i_10 = 0;
 float f_7 = {};
 float h_8 = {};
 float z_4 = {};
 float near_1 = {};
 float fade_1 = {};
 float z2_ = {};
 float near2_ = {};
 int w_3 = {};
 float o = {};
 metal::float2 d_10 = {};
 float r_7 = {};
 metal::float2 e_2 = {};
 float r2_ = {};
 uv_21 = uv_20;
 smear_1 = smear;
 metal::float2 _e22 = uv_21;
 c_10 = metal::mix(metal::float3(0.115, 0.07, 0.055), metal::float3(0.012, 0.015, 0.032), metal::float3(metal::smoothstep(-0.02, 0.42, _e22.y)));
 uint2 loop_bound_14 = uint2(4294967295u);
 bool loop_init_14 = true;
 while(true) {
  if (metal::all(loop_bound_14 == uint2(0u))) { break; }
  loop_bound_14 -= uint2(loop_bound_14.y == 0u, 1u);
  if (!loop_init_14) {
   int _e34 = k_5;
   k_5 = as_type<int>(as_type<uint>(_e34) + as_type<uint>(1));
  }
  loop_init_14 = false;
  int _e30 = k_5;
  if (!((_e30 < 3))) {
   break;
  }
  {
   int _e37 = k_5;
   f_5 = static_cast<float>(_e37);
   float _e41 = f_5;
   s_12 = 7.5 - (_e41 * 2.0);
   metal::float2 _e46 = uv_21;
   float _e48 = s_12;
   float _e50 = f_5;
   x_6 = (_e46.x * _e48) + (_e50 * 9.0);
   float _e55 = x_6;
   id_7 = metal::floor(_e55);
   float _e58 = x_6;
   fx = metal::fract(_e58);
   float _e63 = f_5;
   float _e68 = f_5;
   float _e71 = id_7;
   float _e74 = f_5;
   float _e78 = s_12;
   open = metal::smoothstep(0.05 + (0.1 * _e63), 0.32 + (0.22 * _e68), metal::abs(((_e71 + 0.5) - (_e74 * 9.0)) / _e78));
   float _e85 = id_7;
   float _e88 = f_5;
   float _e92 = hash1_((_e85 * 1.3) + (_e88 * 7.0));
   float _e97 = f_5;
   float _e103 = open;
   tall = ((0.07 + (0.25 * _e92)) * (0.55 + (0.45 * _e97))) * metal::mix(0.45, 1.25, _e103);
   metal::float2 _e107 = uv_21;
   float _e109 = tall;
   float _e112 = fx;
   a_11 = metal::step(_e107.y, _e109) * metal::step(0.03, _e112);
   float _e126 = f_5;
   wall = metal::mix(metal::float3(0.05, 0.036, 0.04), metal::float3(0.008, 0.009, 0.015), metal::float3(0.35 + (0.3 * _e126)));
   float _e133 = id_7;
   float _e136 = hash1_(_e133 + 2.0);
   fine = 15.0 + metal::floor(_e136 * 8.0);
   float _e142 = fx;
   float _e143 = fine;
   metal::float2 _e145 = uv_21;
   float _e147 = s_12;
   win = metal::float2(_e142 * _e143, (_e145.y * _e147) * 24.0);
   metal::float2 _e153 = win;
   float _e155 = id_7;
   float _e160 = f_5;
   wid = (metal::floor(_e153) + metal::float2(_e155 * 31.0)) + metal::float2(_e160 * 77.0);
   metal::float2 _e166 = win;
   wf = metal::abs(metal::fract(_e166) - metal::float2(0.5));
   metal::float2 _e175 = wf;
   metal::float2 _e180 = wf;
   pane = metal::smoothstep(0.46, 0.14, _e175.x) * metal::smoothstep(0.42, 0.12, _e180.y);
   float _e185 = id_7;
   float _e188 = f_5;
   float _e190 = hash1_((_e185 * 4.1) + _e188);
   lively = _e190;
   float _e194 = lively;
   metal::float2 _e196 = win;
   float _e201 = id_7;
   float _e203 = hash1_((metal::floor(_e196.y) * 0.7) + _e201);
   metal::float2 _e206 = wid;
   float _e207 = hash2_(_e206);
   metal::float2 _e210 = uv_21;
   on_3 = metal::step(0.9 - ((0.42 * _e194) * _e203), _e207) * metal::step(0.012, _e210.y);
   metal::float2 _e224 = wid;
   float _e228 = hash2_(_e224 + metal::float2(3.0));
   glow = metal::mix(metal::float3(1.0, 0.62, 0.28), metal::float3(0.7, 0.85, 1.0), metal::float3(metal::step(0.78, _e228)));
   metal::float3 _e233 = c_10;
   metal::float3 _e234 = wall;
   metal::float3 _e235 = glow;
   metal::float3 _e236 = glow;
   float _e238 = pane;
   float _e240 = on_3;
   metal::float2 _e244 = wid;
   float _e248 = hash2_(_e244 + metal::float2(9.0));
   float _e249 = sq(_e248);
   float _e254 = a_11;
   c_10 = metal::mix(_e233, _e234 + ((((_e235 * _e236) * _e238) * _e240) * (0.08 + (0.55 * _e249))), metal::float3(_e254));
   metal::float3 _e257 = c_10;
   float _e264 = f_5;
   float _e267 = a_11;
   metal::float2 _e272 = uv_21;
   c_10 = metal::mix(_e257, metal::float3(0.06, 0.038, 0.034), metal::float3(((0.52 - (0.17 * _e264)) * _e267) * metal::smoothstep(0.3, -0.02, _e272.y)));
   metal::float3 _e278 = c_10;
   metal::float2 _e283 = uv_21;
   float _e293 = f_5;
   c_10 = _e278 + ((metal::float3(0.05, 0.028, 0.02) * metal::exp(-(metal::abs(_e283.y)) * 9.0)) * (0.5 - (0.12 * _e293)));
  }
 }
 Scene _e298 = u;
 zoom = _e298.frame.z * 0.42;
 uint2 loop_bound_15 = uint2(4294967295u);
 bool loop_init_15 = true;
 while(true) {
  if (metal::all(loop_bound_15 == uint2(0u))) { break; }
  loop_bound_15 -= uint2(loop_bound_15.y == 0u, 1u);
  if (!loop_init_15) {
   int _e310 = i_9;
   i_9 = as_type<int>(as_type<uint>(_e310) + as_type<uint>(1));
  }
  loop_init_15 = false;
  int _e306 = i_9;
  if (!((_e306 < 9))) {
   break;
  }
  {
   int _e313 = i_9;
   f_6 = static_cast<float>(_e313);
   float _e317 = zoom;
   float _e320 = f_6;
   z_3 = 1.0 - metal::fract((_e317 * 0.55) + (_e320 / 9.0));
   float _e329 = z_3;
   near = 1.0 / (0.06 + (_e329 * 3.2));
   float _e337 = z_3;
   float _e341 = z_3;
   fade = metal::smoothstep(1.0, 0.8, _e337) * metal::smoothstep(0.0, 0.05, _e341);
   side = 0;
   uint2 loop_bound_16 = uint2(4294967295u);
   bool loop_init_16 = true;
   while(true) {
    if (metal::all(loop_bound_16 == uint2(0u))) { break; }
    loop_bound_16 -= uint2(loop_bound_16.y == 0u, 1u);
    if (!loop_init_16) {
     int _e351 = side;
     side = as_type<int>(as_type<uint>(_e351) + as_type<uint>(1));
    }
    loop_init_16 = false;
    int _e347 = side;
    if (!((_e347 < 2))) {
     break;
    }
    {
     int _e354 = side;
     sg = (static_cast<float>(_e354) * 2.0) - 1.0;
     float _e361 = sg;
     float _e366 = near;
     lamp = metal::float2(_e361 * 0.34, 0.135) * _e366;
     float _e370 = near;
     r_6 = 0.0085 * _e370;
     metal::float2 _e373 = uv_21;
     metal::float2 _e374 = lamp;
     float _e377 = smear_1;
     d_9 = (_e373 - _e374) * metal::float2(1.0, _e377);
     metal::float3 _e381 = c_10;
     metal::float2 _e386 = d_9;
     float _e387 = r_6;
     float _e388 = disc(_e386, _e387);
     metal::float2 _e391 = d_9;
     float _e394 = r_6;
     float _e403 = fade;
     c_10 = _e381 + ((metal::float3(1.0, 0.56, 0.22) * ((_e388 * 1.1) + (metal::exp(-(metal::length(_e391)) / (_e394 * 2.6)) * 0.3))) * _e403);
     float _e407 = near;
     float _e410 = near;
     metal::float2 _e412 = uv_21;
     float _e414 = sg;
     float _e417 = near;
     metal::float2 _e422 = uv_21;
     metal::float2 _e424 = lamp;
     float _e427 = near;
     float _e434 = near;
     metal::float2 _e436 = uv_21;
     post = (metal::smoothstep(0.0016 * _e407, 0.0004 * _e410, metal::abs(_e412.x - ((_e414 * 0.375) * _e417))) * metal::step(_e422.y, _e424.y + (0.01 * _e427))) * metal::step(-0.08 * _e434, _e436.y);
     metal::float3 _e441 = c_10;
     float _e446 = post;
     float _e447 = fade;
     c_10 = metal::mix(_e441, metal::float3(0.012, 0.011, 0.014), metal::float3((_e446 * _e447) * 0.8));
    }
   }
  }
 }
 uint2 loop_bound_17 = uint2(4294967295u);
 bool loop_init_17 = true;
 while(true) {
  if (metal::all(loop_bound_17 == uint2(0u))) { break; }
  loop_bound_17 -= uint2(loop_bound_17.y == 0u, 1u);
  if (!loop_init_17) {
   int _e459 = i_10;
   i_10 = as_type<int>(as_type<uint>(_e459) + as_type<uint>(1));
  }
  loop_init_17 = false;
  int _e455 = i_10;
  if (!((_e455 < 6))) {
   break;
  }
  {
   int _e462 = i_10;
   f_7 = static_cast<float>(_e462);
   float _e465 = f_7;
   float _e470 = hash1_((_e465 * 5.1) + 2.0);
   h_8 = _e470;
   float _e473 = zoom;
   float _e476 = h_8;
   float _e480 = h_8;
   z_4 = 1.0 - metal::fract((_e473 * (0.75 + (0.2 * _e476))) + (_e480 * 3.0));
   float _e489 = z_4;
   near_1 = 1.0 / (0.07 + (_e489 * 3.0));
   float _e497 = z_4;
   float _e501 = z_4;
   fade_1 = metal::smoothstep(1.0, 0.75, _e497) * metal::smoothstep(0.0, 0.08, _e501);
   float _e507 = h_8;
   Scene _e511 = u;
   float _e516 = f_7;
   z2_ = (0.32 + (0.3 * _e507)) + (0.07 * metal::sin((_e511.frame.z * 0.23) + (_e516 * 2.0)));
   float _e526 = z2_;
   near2_ = 1.0 / (0.07 + (_e526 * 3.0));
   w_3 = 0;
   uint2 loop_bound_18 = uint2(4294967295u);
   bool loop_init_18 = true;
   while(true) {
    if (metal::all(loop_bound_18 == uint2(0u))) { break; }
    loop_bound_18 -= uint2(loop_bound_18.y == 0u, 1u);
    if (!loop_init_18) {
     int _e538 = w_3;
     w_3 = as_type<int>(as_type<uint>(_e538) + as_type<uint>(1));
    }
    loop_init_18 = false;
    int _e534 = w_3;
    if (!((_e534 < 2))) {
     break;
    }
    {
     int _e541 = w_3;
     o = (static_cast<float>(_e541) - 0.5) * 0.052;
     metal::float2 _e548 = uv_21;
     float _e552 = f_7;
     float _e560 = o;
     float _e565 = near_1;
     float _e569 = smear_1;
     d_10 = (_e548 - (metal::float2((-0.125 - (0.05 * (_e552 - (metal::floor(_e552 / 2.0) * 2.0)))) + _e560, -0.04) * _e565)) * metal::float2(1.0, _e569);
     float _e574 = near_1;
     r_7 = 0.0075 * _e574;
     metal::float3 _e577 = c_10;
     metal::float2 _e582 = d_10;
     float _e583 = r_7;
     float _e584 = disc(_e582, _e583);
     metal::float2 _e587 = d_10;
     float _e590 = r_7;
     float _e599 = fade_1;
     c_10 = _e577 + ((metal::float3(0.95, 0.97, 1.0) * ((_e584 * 1.6) + (metal::exp(-(metal::length(_e587)) / (_e590 * 2.6)) * 0.2))) * _e599);
     metal::float2 _e602 = uv_21;
     float _e605 = f_7;
     float _e613 = o;
     float _e620 = near2_;
     float _e624 = smear_1;
     e_2 = (_e602 - (metal::float2((0.075 + (0.1 * (_e605 - (metal::floor(_e605 / 2.0) * 2.0)))) + (_e613 * 0.8), -0.038) * _e620)) * metal::float2(1.0, _e624);
     float _e629 = near2_;
     r2_ = 0.0056 * _e629;
     metal::float3 _e632 = c_10;
     metal::float2 _e637 = e_2;
     float _e638 = r2_;
     float _e639 = disc(_e637, _e638);
     metal::float2 _e642 = e_2;
     float _e645 = r2_;
     c_10 = _e632 + (metal::float3(1.0, 0.06, 0.04) * ((_e639 * 1.1) + (metal::exp(-(metal::length(_e642)) / (_e645 * 2.6)) * 0.3)));
    }
   }
  }
 }
 metal::float3 _e655 = c_10;
 return _e655;
}

metal::float3 city(
 metal::float2 uv_22,
 constant Scene& u
) {
 metal::float2 uv_23 = {};
 float horizon = -0.045;
 metal::float2 p_32 = {};
 float d_11 = {};
 float z_5 = {};
 metal::float2 road = {};
 float grain = {};
 float wet = {};
 float jitter = {};
 metal::float3 mirror = metal::float3(0.0);
 int i_11 = 0;
 float k_6 = {};
 metal::float3 c_11 = {};
 float lane = {};
 float dash = {};
 uv_23 = uv_22;
 metal::float2 _e10 = uv_23;
 Scene _e14 = u;
 Scene _e21 = u;
 float _e28 = noise2_(metal::float2(_e21.frame.z * 2.0, 1.0));
 uv_23.y = _e10.y + (0.02 + ((0.0025 * metal::sin(_e14.frame.z * 5.1)) * _e28));
 metal::float2 _e35 = uv_23;
 float _e37 = horizon;
 p_32 = _e35 - metal::float2(0.0, _e37);
 metal::float2 _e41 = p_32;
 if (_e41.y > 0.0) {
  metal::float2 _e45 = p_32;
  metal::float3 _e51 = cityAhead(_e45 + metal::float2(0.0, 0.0), 1.0, u);
  return _e51;
 }
 metal::float2 _e52 = p_32;
 d_11 = -(_e52.y);
 float _e57 = d_11;
 z_5 = 0.16 / (_e57 + 0.004);
 metal::float2 _e62 = p_32;
 float _e64 = z_5;
 float _e68 = z_5;
 Scene _e71 = u;
 road = metal::float2((_e62.x * _e64) * 6.0, (_e68 * 3.0) + (_e71.frame.z * 5.2));
 metal::float2 _e79 = road;
 float _e85 = fbm2_(_e79 * metal::float2(2.2, 1.1), 4);
 grain = _e85;
 metal::float2 _e89 = road;
 float _e98 = fbm2_((_e89 * metal::float2(0.55, 0.22)) + metal::float2(9.0), 4);
 wet = metal::smoothstep(0.32, 0.62, _e98);
 metal::float2 _e101 = p_32;
 metal::float2 _e105 = road;
 float _e110 = noise2_(metal::float2(_e101.x * 190.0, _e105.y * 2.0));
 float _e116 = wet;
 float _e122 = d_11;
 jitter = ((_e110 - 0.5) * (0.012 + (0.05 * (1.0 - _e116)))) * (0.4 + (_e122 * 3.0));
 uint2 loop_bound_19 = uint2(4294967295u);
 bool loop_init_19 = true;
 while(true) {
  if (metal::all(loop_bound_19 == uint2(0u))) { break; }
  loop_bound_19 -= uint2(loop_bound_19.y == 0u, 1u);
  if (!loop_init_19) {
   int _e137 = i_11;
   i_11 = as_type<int>(as_type<uint>(_e137) + as_type<uint>(1));
  }
  loop_init_19 = false;
  int _e133 = i_11;
  if (!((_e133 < 4))) {
   break;
  }
  {
   int _e140 = i_11;
   k_6 = (static_cast<float>(_e140) + 0.5) / 4.0;
   metal::float3 _e147 = mirror;
   metal::float2 _e148 = p_32;
   float _e150 = jitter;
   float _e152 = k_6;
   float _e156 = d_11;
   float _e159 = k_6;
   float _e163 = grain;
   metal::float3 _e171 = cityAhead(metal::float2(_e148.x + (_e150 * (0.5 + _e152)), (_e156 * (0.62 + (0.75 * _e159))) + ((_e163 - 0.45) * 0.04)), 0.3, u);
   mirror = _e147 + _e171;
  }
 }
 metal::float3 _e173 = mirror;
 mirror = _e173 * 0.25;
 float _e181 = grain;
 metal::float3 _e184 = mirror;
 float _e187 = wet;
 float _e192 = d_11;
 c_11 = (metal::float3(0.012, 0.011, 0.013) * (0.6 + _e181)) + ((_e184 * metal::mix(0.26, 0.8, _e187)) * (0.55 + (0.6 * metal::exp(-(_e192) * 5.0))));
 metal::float2 _e202 = p_32;
 float _e204 = z_5;
 lane = metal::abs((_e202.x * _e204) * 6.0);
 metal::float2 _e211 = road;
 float _e219 = lane;
 float _e227 = z_5;
 dash = (metal::step(0.62, metal::fract(_e211.y * 0.3)) * metal::smoothstep(0.045, 0.028, metal::abs(_e219 - 0.62))) * metal::smoothstep(7.0, 1.5, _e227);
 metal::float3 _e231 = c_11;
 float _e236 = dash;
 float _e242 = grain;
 c_11 = _e231 + (((metal::float3(0.42, 0.38, 0.32) * _e236) * 0.16) * metal::smoothstep(0.25, 0.6, _e242));
 metal::float3 _e246 = c_11;
 return _e246;
}

metal::float3 candle(
 metal::float2 uv_24,
 metal::float2 at_3,
 float size_3,
 float seed_6,
 metal::float3 back,
 constant Scene& u
) {
 metal::float2 uv_25 = {};
 metal::float2 at_4 = {};
 float size_4 = {};
 float seed_7 = {};
 metal::float3 back_1 = {};
 metal::float2 p_33 = {};
 float sway = {};
 float flick = {};
 metal::float3 c_12 = {};
 float rim = {};
 float bodyA = {};
 float round = {};
 float under = {};
 metal::float3 wax = {};
 float wick = {};
 float y_2 = {};
 float bendx = {};
 float w_4 = {};
 float f_8 = {};
 metal::float3 hot = {};
 float r_8 = {};
 uv_25 = uv_24;
 at_4 = at_3;
 size_4 = size_3;
 seed_7 = seed_6;
 back_1 = back;
 metal::float2 _e17 = uv_25;
 metal::float2 _e18 = at_4;
 float _e20 = size_4;
 p_33 = (_e17 - _e18) / metal::float2(_e20);
 Scene _e24 = u;
 float _e29 = seed_7;
 float _e33 = seed_7;
 float _e35 = noise2_(metal::float2((_e24.frame.z * 1.1) + (_e29 * 9.0), _e33));
 sway = (_e35 - 0.5) * 0.24;
 Scene _e43 = u;
 float _e48 = seed_7;
 float _e54 = noise2_(metal::float2((_e43.frame.z * 7.0) + (_e48 * 5.0), 2.0));
 flick = 0.86 + (0.14 * _e54);
 metal::float3 _e58 = back_1;
 c_12 = _e58;
 metal::float2 _e61 = p_33;
 float _e65 = seed_7;
 rim = 0.02 * metal::sin((_e61.x * 9.0) + (_e65 * 4.0));
 metal::float2 _e74 = p_33;
 metal::float2 _e81 = p_33;
 float _e85 = rim;
 bodyA = metal::smoothstep(0.302, 0.29, metal::abs(_e74.x)) * metal::smoothstep(0.012, -0.012, (_e81.y + 0.42) + _e85);
 metal::float2 _e92 = p_33;
 float _e96 = sq(_e92.x / 0.31);
 round = metal::sqrt(metal::max(0.0, 1.0 - _e96));
 metal::float2 _e102 = p_33;
 under = metal::max(0.0, -((_e102.y + 0.42)));
 float _e115 = round;
 float _e119 = under;
 float _e129 = under;
 float _e137 = round;
 float _e141 = flick;
 wax = ((metal::float3(0.62, 0.4, 0.26) * (0.1 + (0.32 * _e115))) * metal::exp(-(_e119) * 0.42)) + (((metal::float3(1.0, 0.42, 0.12) * metal::exp(-(_e129) * 2.6)) * (0.55 + (0.5 * _e137))) * _e141);
 metal::float3 _e145 = c_12;
 metal::float3 _e146 = wax;
 float _e147 = bodyA;
 c_12 = metal::mix(_e145, _e146, metal::float3(_e147));
 metal::float2 _e152 = p_33;
 float _e154 = sway;
 metal::float2 _e157 = p_33;
 metal::float2 _e167 = p_33;
 metal::float2 _e171 = p_33;
 wick = (metal::smoothstep(0.018, 0.008, metal::abs(_e152.x - ((_e154 * 0.12) * (_e157.y + 0.42)))) * metal::step(-0.42, _e167.y)) * metal::step(_e171.y, -0.16);
 metal::float3 _e178 = c_12;
 float _e183 = wick;
 c_12 = metal::mix(_e178, metal::float3(0.03, 0.015, 0.01), metal::float3(_e183));
 metal::float2 _e186 = p_33;
 y_2 = (_e186.y + 0.27) / 0.92;
 metal::float2 _e193 = p_33;
 float _e195 = sway;
 float _e196 = y_2;
 float _e198 = y_2;
 bendx = _e193.x - (((_e195 * _e196) * _e198) * 0.9);
 float _e205 = y_2;
 float _e213 = y_2;
 w_4 = ((0.17 * metal::pow(metal::clamp(_e205, 0.0, 1.0), 0.42)) * metal::pow(metal::clamp(1.0 - _e213, 0.0, 1.0), 0.78)) * 1.9;
 float _e226 = bendx;
 float _e229 = w_4;
 float _e234 = y_2;
 float _e237 = y_2;
 f_8 = (metal::smoothstep(1.0, 0.25, metal::abs(_e226) / metal::max(0.001, _e229)) * metal::step(0.0, _e234)) * metal::step(_e237, 1.0);
 float _e252 = f_8;
 float _e260 = y_2;
 hot = metal::mix(metal::float3(1.0, 0.5, 0.12), metal::float3(1.0, 0.86, 0.55), metal::float3(metal::smoothstep(0.1, 0.75, _e252))) * metal::mix(1.0, 0.7, metal::smoothstep(0.55, 1.0, _e260));
 metal::float3 _e275 = hot;
 float _e278 = y_2;
 hot = metal::mix(metal::float3(0.060000002, 0.10800001, 0.45000002), _e275, metal::float3(metal::smoothstep(0.03, 0.26, _e278)));
 metal::float3 _e282 = hot;
 float _e285 = y_2;
 float _e290 = sq((_e285 - 0.16) * 9.0);
 float _e296 = f_8;
 hot = _e282 * (1.0 - ((0.5 * metal::exp(-(_e290))) * metal::smoothstep(0.4, 1.0, _e296)));
 metal::float3 _e301 = c_12;
 metal::float3 _e302 = hot;
 float _e305 = flick;
 float _e307 = f_8;
 c_12 = metal::mix(_e301, (_e302 * 2.6) * _e305, metal::float3(_e307));
 metal::float2 _e310 = p_33;
 r_8 = metal::length((_e310 * metal::float2(1.0, 0.8)) - metal::float2(0.0, 0.08));
 metal::float3 _e321 = c_12;
 float _e326 = r_8;
 float _e333 = r_8;
 float _e342 = flick;
 Scene _e346 = u;
 return _e321 + (((metal::float3(1.0, 0.45, 0.14) * ((metal::exp(-(_e326) * 2.4) * 0.38) + (metal::exp(-(_e333) * 0.75) * 0.085))) * _e342) * (1.0 + (0.2 * _e346.frame.w)));
}

metal::float3 petals(
 metal::float2 uv_26,
 metal::float3 back_2,
 constant Scene& u
) {
 metal::float2 uv_27 = {};
 metal::float3 back_3 = {};
 metal::float3 c_13 = {};
 int i_12 = 0;
 float f_9 = {};
 float h_9 = {};
 float h2_ = {};
 float z_6 = {};
 float cyc = {};
 float turnNo = {};
 float along = {};
 metal::float2 at_5 = {};
 metal::float2 p_34 = {};
 float tip = {};
 float shape_1 = {};
 float soft = {};
 float a_12 = {};
 float curl = {};
 float vein = {};
 metal::float3 rose = {};
 uv_27 = uv_26;
 back_3 = back_2;
 metal::float3 _e11 = back_3;
 c_13 = _e11;
 uint2 loop_bound_20 = uint2(4294967295u);
 bool loop_init_20 = true;
 while(true) {
  if (metal::all(loop_bound_20 == uint2(0u))) { break; }
  loop_bound_20 -= uint2(loop_bound_20.y == 0u, 1u);
  if (!loop_init_20) {
   int _e19 = i_12;
   i_12 = as_type<int>(as_type<uint>(_e19) + as_type<uint>(1));
  }
  loop_init_20 = false;
  int _e15 = i_12;
  if (!((_e15 < 16))) {
   break;
  }
  {
   int _e22 = i_12;
   f_9 = static_cast<float>(_e22);
   float _e25 = f_9;
   float _e30 = hash1_((_e25 * 3.3) + 1.0);
   h_9 = _e30;
   float _e32 = f_9;
   float _e37 = hash1_((_e32 * 7.9) + 2.0);
   h2_ = _e37;
   float _e41 = h_9;
   float _e43 = h_9;
   z_6 = 0.55 + ((1.7 * _e41) * _e43);
   Scene _e47 = u;
   float _e52 = h2_;
   float _e56 = z_6;
   float _e59 = h2_;
   cyc = ((_e47.frame.z * (0.055 + (0.03 * _e52))) * metal::sqrt(_e56)) + (_e59 * 5.0);
   float _e64 = cyc;
   turnNo = metal::floor(_e64);
   float _e67 = cyc;
   along = metal::fract(_e67);
   float _e70 = f_9;
   float _e71 = turnNo;
   float _e75 = hash1_(_e70 + (_e71 * 1.7));
   Scene _e81 = u;
   float _e86 = f_9;
   float _e93 = along;
   at_5 = metal::float2(((_e75 - 0.5) * 2.3) + (0.13 * metal::sin((_e81.frame.z * 0.8) + _e86)), 0.72 - (1.45 * _e93));
   metal::float2 _e98 = uv_27;
   metal::float2 _e99 = at_5;
   float _e101 = f_9;
   Scene _e104 = u;
   float _e109 = f_9;
   metal::float2 _e115 = turn(_e98 - _e99, (_e101 * 1.9) + (metal::sin((_e104.frame.z * 0.7) + _e109) * 0.9));
   float _e117 = z_6;
   p_34 = _e115 / metal::float2(0.05 * _e117);
   Scene _e124 = u;
   float _e128 = h_9;
   float _e131 = f_9;
   tip = 0.35 + (0.65 * metal::abs(metal::cos((_e124.frame.z * (0.8 + _e128)) + (_e131 * 2.0))));
   metal::float2 _e141 = p_34;
   float _e143 = tip;
   p_34.y = _e141.y / _e143;
   metal::float2 _e145 = p_34;
   metal::float2 _e147 = p_34;
   metal::float2 _e150 = p_34;
   metal::float2 _e153 = p_34;
   metal::float2 _e162 = p_34;
   metal::float2 _e169 = p_34;
   shape_1 = metal::length(metal::float2(_e145.x, _e147.y + ((0.28 * _e150.x) * _e153.x))) + ((0.22 * metal::smoothstep(0.35, 0.0, metal::abs(_e162.x))) * metal::smoothstep(0.4, 1.0, _e169.y));
   float _e177 = z_6;
   soft = 0.03 + (0.3 * metal::abs(_e177 - 1.15));
   float _e185 = soft;
   float _e190 = soft;
   float _e192 = shape_1;
   a_12 = metal::smoothstep(1.0 + (_e185 * 0.5), 1.0 - _e190, _e192);
   metal::float2 _e197 = p_34;
   metal::float2 _e202 = p_34;
   float _e207 = shape_1;
   curl = metal::clamp(((0.55 + (0.45 * _e197.y)) - (0.25 * _e202.x)) + (0.25 * _e207), 0.0, 1.2);
   metal::float2 _e216 = p_34;
   metal::float2 _e220 = p_34;
   float _e225 = f_9;
   float _e230 = noise2_(metal::float2(_e216.x * 9.0, _e220.y * 1.6) + metal::float2(_e225 * 7.0));
   vein = 0.93 + (0.1 * (_e230 - 0.5));
   float _e244 = curl;
   float _e247 = vein;
   metal::float2 _e254 = at_5;
   rose = (metal::mix(metal::float3(0.16, 0.004, 0.018), metal::float3(0.78, 0.045, 0.085), metal::float3(_e244)) * _e247) * (0.35 + (0.65 * metal::smoothstep(0.65, -0.45, _e254.y)));
   metal::float3 _e261 = c_13;
   metal::float3 _e262 = rose;
   float _e267 = shape_1;
   float _e277 = a_12;
   float _e280 = along;
   c_13 = metal::mix(_e261, _e262 + ((metal::float3(0.3, 0.08, 0.03) * metal::pow(metal::clamp(_e267, 0.0, 1.0), 5.0)) * 0.5), metal::float3((_e277 * metal::smoothstep(0.0, 0.05, _e280)) * 0.96));
  }
 }
 metal::float3 _e287 = c_13;
 return _e287;
}

metal::float3 love(
 metal::float2 uv_28,
 constant Scene& u
) {
 metal::float2 uv_29 = {};
 metal::float3 c_14 = {};
 int i_13 = 0;
 float f_10 = {};
 metal::float2 at_6 = {};
 float r_9 = {};
 float glim = {};
 float table = -0.385;
 metal::float2 q_9 = {};
 float mir = 1.0;
 metal::float3 k_7 = {};
 uv_29 = uv_28;
 metal::float2 _e20 = uv_29;
 c_14 = metal::mix(metal::float3(0.04, 0.01, 0.012), metal::float3(0.012, 0.004, 0.008), metal::float3(metal::smoothstep(-0.4, 0.5, _e20.y)));
 uint2 loop_bound_21 = uint2(4294967295u);
 bool loop_init_21 = true;
 while(true) {
  if (metal::all(loop_bound_21 == uint2(0u))) { break; }
  loop_bound_21 -= uint2(loop_bound_21.y == 0u, 1u);
  if (!loop_init_21) {
   int _e32 = i_13;
   i_13 = as_type<int>(as_type<uint>(_e32) + as_type<uint>(1));
  }
  loop_init_21 = false;
  int _e28 = i_13;
  if (!((_e28 < 26))) {
   break;
  }
  {
   int _e35 = i_13;
   f_10 = static_cast<float>(_e35);
   float _e38 = f_10;
   float _e41 = hash1_(_e38 * 2.1);
   float _e46 = f_10;
   float _e51 = hash1_((_e46 * 4.7) + 1.0);
   Scene _e58 = u;
   float _e63 = f_10;
   Scene _e66 = u;
   float _e71 = f_10;
   at_6 = metal::float2((_e41 * 2.4) - 1.2, (_e51 * 1.0) - 0.38) + (0.014 * metal::float2(metal::sin((_e58.frame.z * 0.2) + _e63), metal::cos((_e66.frame.z * 0.17) + (_e71 * 1.3))));
   float _e82 = f_10;
   float _e85 = hash1_(_e82 * 9.1);
   r_9 = 0.028 + (0.058 * _e85);
   Scene _e91 = u;
   float _e95 = f_10;
   float _e96 = hash1_(_e95);
   float _e99 = f_10;
   glim = 0.7 + (0.3 * metal::sin((_e91.frame.z * (0.7 + _e96)) + _e99));
   metal::float3 _e105 = c_14;
   float _e114 = f_10;
   float _e117 = hash1_(_e114 * 6.0);
   metal::float2 _e120 = uv_29;
   metal::float2 _e121 = at_6;
   float _e123 = r_9;
   float _e124 = disc(_e120 - _e121, _e123);
   float _e128 = glim;
   c_14 = _e105 + (((metal::mix(metal::float3(1.0, 0.5, 0.18), metal::float3(1.0, 0.28, 0.22), metal::float3(_e117)) * _e124) * 0.17) * _e128);
  }
 }
 metal::float2 _e134 = uv_29;
 q_9 = _e134;
 metal::float2 _e138 = uv_29;
 float _e140 = table;
 if (_e138.y < _e140) {
  {
   float _e144 = table;
   metal::float2 _e146 = uv_29;
   q_9.y = (2.0 * _e144) - _e146.y;
   float _e150 = table;
   metal::float2 _e151 = uv_29;
   mir = 0.3 * metal::exp(-((_e150 - _e151.y)) * 5.0);
   metal::float2 _e160 = q_9;
   metal::float2 _e162 = uv_29;
   metal::float2 _e166 = uv_29;
   float _e171 = noise2_(metal::float2(_e162.x * 60.0, _e166.y * 14.0));
   q_9.x = _e160.x + ((_e171 - 0.5) * 0.012);
  }
 }
 metal::float3 _e177 = c_14;
 k_7 = _e177;
 metal::float2 _e179 = q_9;
 metal::float3 _e187 = k_7;
 metal::float3 _e188 = candle(_e179, metal::float2(-0.6, -0.1), 0.2, 1.0, _e187, u);
 k_7 = _e188;
 metal::float2 _e189 = q_9;
 metal::float3 _e197 = k_7;
 metal::float3 _e198 = candle(_e189, metal::float2(-0.4, -0.215), 0.155, 2.0, _e197, u);
 k_7 = _e198;
 metal::float2 _e199 = q_9;
 metal::float3 _e206 = k_7;
 metal::float3 _e207 = candle(_e199, metal::float2(0.66, -0.055), 0.215, 3.0, _e206, u);
 k_7 = _e207;
 metal::float2 _e208 = q_9;
 metal::float3 _e215 = k_7;
 metal::float3 _e216 = candle(_e208, metal::float2(0.45, -0.235), 0.145, 4.0, _e215, u);
 k_7 = _e216;
 metal::float2 _e217 = uv_29;
 float _e219 = table;
 if (_e217.y < _e219) {
  metal::float3 _e221 = k_7;
  float _e222 = mir;
  metal::float2 _e230 = uv_29;
  float _e236 = fbm2_(_e230 * metal::float2(5.0, 40.0), 4);
  k_7 = (_e221 * _e222) + (metal::float3(0.03, 0.012, 0.008) * (0.6 + (0.5 * _e236)));
 }
 metal::float2 _e241 = uv_29;
 metal::float3 _e242 = k_7;
 metal::float3 _e243 = petals(_e241, _e242, u);
 return _e243;
}

metal::float3 concert(
 metal::float2 uv_30,
 constant Scene& u
) {
 metal::float2 uv_31 = {};
 metal::float3 c_15 = {};
 float haze = {};
 metal::float3 beams = metal::float3(0.0);
 int i_14 = 0;
 float f_11 = {};
 metal::float2 from = {};
 float swing = {};
 metal::float2 d_12 = {};
 metal::float2 q_10 = {};
 float len = {};
 float w_5 = {};
 float core = {};
 float dust_1 = {};
 metal::float3 hue_2 = {};
 float lens = {};
 float wash = {};
 float truss = {};
 int row = 0;
 float r_10 = {};
 float s_13 = {};
 float base_4 = {};
 float x_7 = {};
 float shade_2 = {};
 float rimLight = {};
 int n_14 = {};
 float id_8 = {};
 float h_10 = {};
 float h2_1 = {};
 float jump = {};
 metal::float2 p_35 = {};
 float head = {};
 float neck = {};
 float shoulders = {};
 float body_2 = {};
 float local_3 = {};
 float sg_1 = {};
 float wave = {};
 metal::float2 a_13 = {};
 metal::float2 b_3 = {};
 metal::float2 e_3 = {};
 metal::float2 ab = {};
 metal::float2 pa = {};
 float arm = {};
 metal::float2 be = {};
 metal::float2 pb = {};
 float k_8 = {};
 float a1_ = {};
 float edge_1 = {};
 metal::float3 dark = {};
 uv_31 = uv_30;
 metal::float2 _e20 = uv_31;
 c_15 = metal::mix(metal::float3(0.045, 0.018, 0.06), metal::float3(0.008, 0.006, 0.018), metal::float3(metal::smoothstep(-0.3, 0.45, _e20.y)));
 metal::float2 _e28 = uv_31;
 Scene _e33 = u;
 Scene _e38 = u;
 float _e47 = fbm2_((_e28 * metal::float2(1.9, 2.6)) + metal::float2(_e33.frame.z * 0.07, -(_e38.frame.z) * 0.035), 5);
 haze = 0.55 + (0.9 * _e47);
 uint2 loop_bound_22 = uint2(4294967295u);
 bool loop_init_22 = true;
 while(true) {
  if (metal::all(loop_bound_22 == uint2(0u))) { break; }
  loop_bound_22 -= uint2(loop_bound_22.y == 0u, 1u);
  if (!loop_init_22) {
   int _e60 = i_14;
   i_14 = as_type<int>(as_type<uint>(_e60) + as_type<uint>(1));
  }
  loop_init_22 = false;
  int _e56 = i_14;
  if (!((_e56 < 9))) {
   break;
  }
  {
   int _e63 = i_14;
   f_11 = static_cast<float>(_e63);
   float _e66 = f_11;
   float _e73 = f_11;
   from = metal::float2((_e66 - 4.0) * 0.215, 0.445 + (0.014 * (_e73 - (metal::floor(_e73 / 2.0) * 2.0))));
   Scene _e83 = u;
   float _e88 = f_11;
   Scene _e95 = u;
   float _e100 = f_11;
   swing = (metal::sin((_e83.frame.z * 0.55) + (_e88 * 0.75)) * 0.55) + (metal::sin((_e95.frame.z * 0.23) + (_e100 * 1.9)) * 0.22);
   metal::float2 _e109 = uv_31;
   metal::float2 _e110 = from;
   d_12 = _e109 - _e110;
   metal::float2 _e113 = d_12;
   float _e114 = swing;
   metal::float2 _e115 = turn(_e113, _e114);
   q_10 = _e115;
   metal::float2 _e118 = q_10;
   len = metal::max(0.0, -(_e118.y));
   float _e124 = len;
   w_5 = 0.01 + (_e124 * 0.095);
   metal::float2 _e129 = q_10;
   float _e131 = w_5;
   float _e133 = sq(_e129.x / _e131);
   metal::float2 _e136 = q_10;
   core = metal::exp(-(_e133)) * metal::step(_e136.y, 0.0);
   float _e142 = haze;
   metal::float2 _e145 = q_10;
   metal::float2 _e149 = q_10;
   Scene _e153 = u;
   float _e160 = f_11;
   float _e165 = noise2_(metal::float2(_e145.x * 26.0, (_e149.y * 7.0) + (_e153.frame.z * 0.5)) + metal::float2(_e160 * 9.0));
   dust_1 = _e142 * (0.65 + (0.7 * _e165));
   float _e180 = f_11;
   Scene _e183 = u;
   float _e199 = f_11;
   Scene _e200 = u;
   float _e208 = _e199 + (metal::floor(_e200.frame.z * 0.12) * 2.0);
   hue_2 = metal::mix(metal::mix(metal::float3(0.2, 0.32, 1.0), metal::float3(1.0, 0.16, 0.6), metal::float3(0.5 + (0.5 * metal::sin((_e180 * 1.1) + (_e183.frame.z * 0.21))))), metal::float3(1.0, 0.62, 0.3), metal::float3(metal::step(6.5, _e208 - (metal::floor(_e208 / 9.0) * 9.0))));
   metal::float3 _e218 = beams;
   metal::float3 _e219 = hue_2;
   float _e220 = core;
   float _e222 = dust_1;
   float _e226 = len;
   Scene _e234 = u;
   beams = _e218 + ((((_e219 * _e220) * _e222) * (0.62 / (1.0 + (_e226 * 2.0)))) * (0.65 + (0.75 * _e234.frame.w)));
   metal::float2 _e241 = d_12;
   lens = metal::length(_e241);
   metal::float3 _e244 = beams;
   metal::float3 _e245 = hue_2;
   metal::float2 _e251 = d_12;
   float _e253 = disc(_e251, 0.0105);
   float _e256 = lens;
   metal::float2 _e265 = d_12;
   float _e269 = sq(_e265.y * 9.0);
   metal::float2 _e270 = d_12;
   Scene _e283 = u;
   beams = _e244 + ((((_e245 * 0.5) + metal::float3(0.5)) * (((_e253 * 1.8) + (metal::exp(-(_e256) * 46.0) * 0.9)) + (0.0011 / ((_e269 + (metal::abs(_e270.x) * 0.55)) + 0.012)))) * (0.7 + (0.5 * _e283.frame.w)));
  }
 }
 metal::float3 _e290 = c_15;
 metal::float3 _e291 = beams;
 c_15 = _e290 + _e291;
 metal::float2 _e293 = uv_31;
 float _e299 = sq((_e293.y + 0.155) * 5.6);
 metal::float2 _e302 = uv_31;
 float _e306 = sq(_e302.x * 0.95);
 wash = metal::exp(-(_e299)) * metal::exp(-(_e306));
 metal::float3 _e311 = c_15;
 Scene _e322 = u;
 float _e332 = wash;
 float _e334 = haze;
 Scene _e338 = u;
 c_15 = _e311 + (((metal::mix(metal::float3(0.95, 0.26, 0.5), metal::float3(0.95, 0.6, 0.42), metal::float3(0.5 + (0.5 * metal::sin(_e322.frame.z * 0.31)))) * _e332) * _e334) * (0.2 + (0.22 * _e338.frame.w)));
 metal::float2 _e347 = uv_31;
 metal::float2 _e355 = uv_31;
 truss = metal::smoothstep(0.012, 0.009, metal::abs(_e347.y - 0.468)) + metal::smoothstep(0.0035, 0.002, metal::abs(metal::abs(_e355.y - 0.468) - 0.018));
 metal::float3 _e366 = c_15;
 float _e369 = truss;
 c_15 = metal::mix(_e366, metal::float3(0.01), metal::float3(metal::clamp(_e369, 0.0, 1.0) * 0.8));
 uint2 loop_bound_23 = uint2(4294967295u);
 bool loop_init_23 = true;
 while(true) {
  if (metal::all(loop_bound_23 == uint2(0u))) { break; }
  loop_bound_23 -= uint2(loop_bound_23.y == 0u, 1u);
  if (!loop_init_23) {
   int _e383 = row;
   row = as_type<int>(as_type<uint>(_e383) + as_type<uint>(1));
  }
  loop_init_23 = false;
  int _e379 = row;
  if (!((_e379 < 4))) {
   break;
  }
  {
   int _e386 = row;
   r_10 = static_cast<float>(_e386);
   float _e390 = r_10;
   s_13 = 15.0 - (_e390 * 3.1);
   float _e397 = r_10;
   base_4 = -0.235 - (_e397 * 0.062);
   metal::float2 _e402 = uv_31;
   float _e404 = s_13;
   float _e406 = r_10;
   x_7 = (_e402.x * _e404) + (_e406 * 5.7);
   shade_2 = 0.0;
   rimLight = 0.0;
   n_14 = -1;
   uint2 loop_bound_24 = uint2(4294967295u);
   bool loop_init_24 = true;
   while(true) {
    if (metal::all(loop_bound_24 == uint2(0u))) { break; }
    loop_bound_24 -= uint2(loop_bound_24.y == 0u, 1u);
    if (!loop_init_24) {
     int _e422 = n_14;
     n_14 = as_type<int>(as_type<uint>(_e422) + as_type<uint>(1));
    }
    loop_init_24 = false;
    int _e418 = n_14;
    if (!((_e418 <= 1))) {
     break;
    }
    {
     float _e425 = x_7;
     int _e427 = n_14;
     id_8 = metal::floor(_e425) + static_cast<float>(_e427);
     float _e431 = id_8;
     float _e434 = r_10;
     float _e438 = hash1_((_e431 * 1.7) + (_e434 * 13.0));
     h_10 = _e438;
     float _e440 = id_8;
     float _e443 = r_10;
     float _e447 = hash1_((_e440 * 3.9) + (_e443 * 5.0));
     h2_1 = _e447;
     float _e451 = h2_1;
     Scene _e454 = u;
     float _e459 = h_10;
     Scene _e468 = u;
     jump = (((0.35 + (0.65 * _e451)) * metal::abs(metal::sin((_e454.frame.z * 2.6) + (_e459 * 2.0)))) * 0.1) + (_e468.frame.w * 0.05);
     float _e475 = x_7;
     float _e476 = id_8;
     float _e480 = h_10;
     metal::float2 _e486 = uv_31;
     float _e488 = base_4;
     float _e490 = s_13;
     float _e492 = jump;
     float _e494 = h2_1;
     p_35 = metal::float2(((_e475 - _e476) - 0.5) - ((_e480 - 0.5) * 0.4), (((_e486.y - _e488) * _e490) - _e492) - ((_e494 - 0.5) * 0.35));
     metal::float2 _e502 = p_35;
     head = metal::length((_e502 - metal::float2(0.0, 0.1)) * metal::float2(1.12, 0.9)) - 0.215;
     metal::float2 _e515 = p_35;
     metal::float2 _e520 = p_35;
     metal::float2 _e524 = p_35;
     neck = metal::max(metal::abs(_e515.x) - 0.085, metal::max(_e520.y - 0.0, -(_e524.y) - 0.5));
     metal::float2 _e532 = p_35;
     shoulders = metal::length(metal::max(metal::abs(_e532 - metal::float2(0.0, -1.42)) - metal::float2(0.2, 0.78), metal::float2(0.0))) - 0.27;
     float _e550 = head;
     float _e551 = neck;
     float _e553 = shoulders;
     body_2 = metal::min(metal::min(_e550, _e551), _e553);
     float _e556 = h_10;
     if (_e556 > 0.52) {
      {
       float _e559 = h2_1;
       if (_e559 > 0.5) {
        local_3 = 1.0;
       } else {
        local_3 = -1.0;
       }
       float _e566 = local_3;
       sg_1 = _e566;
       Scene _e568 = u;
       float _e573 = h_10;
       wave = metal::sin((_e568.frame.z * 2.6) + (_e573 * 9.0)) * 0.1;
       float _e581 = sg_1;
       a_13 = metal::float2(_e581 * 0.4, -0.55);
       float _e588 = sg_1;
       float _e590 = wave;
       b_3 = metal::float2(_e588 * (0.46 + _e590), 0.1);
       float _e596 = sg_1;
       float _e598 = wave;
       float _e605 = h2_1;
       e_3 = metal::float2(_e596 * (0.3 + (_e598 * 1.8)), 0.72 + (0.2 * _e605));
       metal::float2 _e610 = b_3;
       metal::float2 _e611 = a_13;
       ab = _e610 - _e611;
       metal::float2 _e614 = p_35;
       metal::float2 _e615 = a_13;
       pa = _e614 - _e615;
       metal::float2 _e618 = pa;
       metal::float2 _e619 = ab;
       metal::float2 _e620 = pa;
       metal::float2 _e621 = ab;
       metal::float2 _e623 = ab;
       metal::float2 _e624 = ab;
       arm = metal::length(_e618 - (_e619 * metal::clamp(metal::dot(_e620, _e621) / metal::dot(_e623, _e624), 0.0, 1.0))) - 0.09;
       metal::float2 _e636 = e_3;
       metal::float2 _e637 = b_3;
       be = _e636 - _e637;
       metal::float2 _e640 = p_35;
       metal::float2 _e641 = b_3;
       pb = _e640 - _e641;
       metal::float2 _e644 = pb;
       metal::float2 _e645 = be;
       metal::float2 _e647 = be;
       metal::float2 _e648 = be;
       k_8 = metal::clamp(metal::dot(_e644, _e645) / metal::dot(_e647, _e648), 0.0, 1.0);
       float _e655 = arm;
       metal::float2 _e656 = pb;
       metal::float2 _e657 = be;
       float _e658 = k_8;
       float _e664 = k_8;
       arm = metal::min(_e655, metal::length(_e656 - (_e657 * _e658)) - (0.078 - (0.022 * _e664)));
       float _e669 = arm;
       metal::float2 _e670 = p_35;
       metal::float2 _e671 = e_3;
       arm = metal::min(_e669, metal::length(((_e670 - _e671) - metal::float2(0.0, 0.06)) * metal::float2(1.25, 0.85)) - 0.078);
       float _e685 = body_2;
       float _e686 = arm;
       body_2 = metal::min(_e685, _e686);
      }
     }
     float _e690 = r_10;
     float _e696 = r_10;
     float _e699 = body_2;
     a1_ = metal::smoothstep(0.02 + (0.012 * _e690), -0.02 - (0.012 * _e696), _e699);
     float _e705 = body_2;
     float _e707 = a1_;
     metal::float2 _e711 = p_35;
     edge_1 = (metal::smoothstep(-0.05, 0.0, _e705) * _e707) * metal::smoothstep(0.02, 0.34, _e711.y);
     float _e716 = rimLight;
     float _e717 = edge_1;
     float _e718 = a1_;
     rimLight = metal::mix(_e716, _e717, _e718);
     float _e720 = shade_2;
     float _e721 = a1_;
     shade_2 = metal::max(_e720, _e721);
    }
   }
   float _e728 = r_10;
   dark = metal::float3(0.007, 0.004, 0.009) * (1.0 - (_e728 * 0.22));
   metal::float3 _e734 = c_15;
   metal::float3 _e735 = dark;
   float _e740 = rimLight;
   float _e744 = r_10;
   Scene _e750 = u;
   float _e757 = shade_2;
   c_15 = metal::mix(_e734, _e735 + (((metal::float3(0.85, 0.3, 0.5) * _e740) * (0.2 - (0.045 * _e744))) * (0.7 + (0.6 * _e750.frame.w))), metal::float3(_e757));
   metal::float3 _e760 = c_15;
   float _e765 = haze;
   float _e767 = wash;
   c_15 = _e760 + (((metal::float3(0.3, 0.09, 0.17) * _e765) * _e767) * 0.05);
  }
 }
 metal::float3 _e772 = c_15;
 return _e772;
}

float pineRow(
 metal::float2 uv_32,
 float s_14,
 float seed_8
) {
 metal::float2 uv_33 = {};
 float s_15 = {};
 float seed_9 = {};
 float x_8 = {};
 float best = 0.0;
 int n_15 = -1;
 float id_9 = {};
 float h_11 = {};
 float tall_1 = {};
 metal::float2 p_36 = {};
 float up = {};
 float tier = {};
 float ragged = {};
 float w_6 = {};
 float a_14 = {};
 uv_33 = uv_32;
 s_15 = s_14;
 seed_9 = seed_8;
 metal::float2 _e13 = uv_33;
 float _e15 = s_15;
 float _e17 = seed_9;
 x_8 = (_e13.x * _e15) + (_e17 * 7.0);
 uint2 loop_bound_25 = uint2(4294967295u);
 bool loop_init_25 = true;
 while(true) {
  if (metal::all(loop_bound_25 == uint2(0u))) { break; }
  loop_bound_25 -= uint2(loop_bound_25.y == 0u, 1u);
  if (!loop_init_25) {
   int _e31 = n_15;
   n_15 = as_type<int>(as_type<uint>(_e31) + as_type<uint>(1));
  }
  loop_init_25 = false;
  int _e27 = n_15;
  if (!((_e27 <= 1))) {
   break;
  }
  {
   float _e34 = x_8;
   int _e36 = n_15;
   id_9 = metal::floor(_e34) + static_cast<float>(_e36);
   float _e40 = id_9;
   float _e43 = seed_9;
   float _e45 = hash1_((_e40 * 2.3) + _e43);
   h_11 = _e45;
   float _e49 = h_11;
   tall_1 = 0.9 + (1.1 * _e49);
   float _e53 = x_8;
   float _e54 = id_9;
   float _e58 = h_11;
   metal::float2 _e64 = uv_33;
   float _e66 = s_15;
   p_36 = metal::float2(((_e53 - _e54) - 0.5) - ((_e58 - 0.5) * 0.5), _e64.y * _e66);
   metal::float2 _e70 = p_36;
   float _e72 = tall_1;
   up = metal::clamp(_e70.y / _e72, 0.0, 1.0);
   float _e78 = up;
   metal::float2 _e82 = p_36;
   float _e88 = id_9;
   float _e89 = up;
   float _e94 = hash1_(_e88 + metal::floor(_e89 * 13.0));
   tier = metal::fract(((_e78 * 13.0) + (0.9 * metal::abs(_e82.x))) + (0.35 * _e94));
   metal::float2 _e99 = p_36;
   metal::float2 _e103 = p_36;
   float _e108 = id_9;
   float _e113 = noise2_(metal::float2(_e99.x * 17.0, _e103.y * 19.0) + metal::float2(_e108 * 3.0));
   metal::float2 _e115 = p_36;
   metal::float2 _e119 = p_36;
   float _e124 = id_9;
   float _e127 = noise2_(metal::float2(_e115.x * 41.0, _e119.y * 44.0) + metal::float2(_e124));
   ragged = _e113 + (0.5 * _e127);
   float _e132 = up;
   float _e141 = tier;
   float _e148 = up;
   float _e153 = ragged;
   w_6 = ((metal::pow(1.0 - _e132, 0.85) * 0.4) * (0.62 + (0.38 * (1.0 - _e141)))) + (((0.1 * (1.0 - _e148)) + 0.012) * (_e153 - 0.85));
   metal::float2 _e162 = p_36;
   float _e165 = w_6;
   metal::float2 _e168 = p_36;
   float _e170 = tall_1;
   a_14 = metal::smoothstep(0.012, -0.012, metal::abs(_e162.x) - _e165) * metal::step(_e168.y, _e170);
   float _e174 = best;
   float _e175 = a_14;
   best = metal::max(_e174, _e175);
  }
 }
 float _e177 = best;
 return _e177;
}

metal::float3 snow(
 metal::float2 uv_34,
 constant Scene& u
) {
 metal::float2 uv_35 = {};
 metal::float3 c_16 = {};
 float fogy = {};
 int k_9 = 0;
 float f_12 = {};
 float base_5 = {};
 float s_16 = {};
 metal::float2 p_37 = {};
 float local_4 = {};
 float a_15 = {};
 metal::float3 far_3 = {};
 metal::float3 near_2 = {};
 metal::float3 tree = {};
 float load = {};
 float drift = {};
 int k_10 = 0;
 float f_13 = {};
 float s_17 = {};
 metal::float2 q_11 = {};
 metal::float2 id_10 = {};
 metal::float2 h_12 = {};
 metal::float2 d_13 = {};
 float r_11 = {};
 float soft_1 = {};
 float flake = {};
 uv_35 = uv_34;
 metal::float2 _e20 = uv_35;
 c_16 = metal::mix(metal::float3(0.15, 0.185, 0.245), metal::float3(0.02, 0.03, 0.058), metal::float3(metal::smoothstep(-0.15, 0.5, _e20.y)));
 metal::float3 _e26 = c_16;
 metal::float2 _e31 = uv_35;
 c_16 = _e26 + ((metal::float3(0.3, 0.34, 0.42) * metal::exp(-(metal::length((_e31 - metal::float2(-0.45, 0.27)) * metal::float2(1.0, 1.2))) * 3.6)) * 0.55);
 metal::float2 _e50 = uv_35;
 Scene _e54 = u;
 metal::float2 _e60 = uv_35;
 float _e66 = fbm2_(metal::float2((_e50.x * 1.4) + (_e54.frame.z * 0.015), _e60.y * 3.0), 5);
 fogy = _e66;
 uint2 loop_bound_26 = uint2(4294967295u);
 bool loop_init_26 = true;
 while(true) {
  if (metal::all(loop_bound_26 == uint2(0u))) { break; }
  loop_bound_26 -= uint2(loop_bound_26.y == 0u, 1u);
  if (!loop_init_26) {
   int _e74 = k_9;
   k_9 = as_type<int>(as_type<uint>(_e74) + as_type<uint>(1));
  }
  loop_init_26 = false;
  int _e70 = k_9;
  if (!((_e70 < 5))) {
   break;
  }
  {
   int _e77 = k_9;
   f_12 = static_cast<float>(_e77);
   float _e82 = f_12;
   metal::float2 _e87 = uv_35;
   float _e90 = f_12;
   float _e93 = f_12;
   base_5 = (-0.125 - (_e82 * 0.046)) + (0.018 * metal::sin((_e87.x * (2.0 + _e90)) + (_e93 * 2.0)));
   float _e102 = f_12;
   s_16 = 13.0 - (_e102 * 2.35);
   metal::float2 _e107 = uv_35;
   metal::float2 _e109 = uv_35;
   float _e111 = base_5;
   p_37 = metal::float2(_e107.x, _e109.y - _e111);
   metal::float2 _e115 = p_37;
   if (_e115.y < 0.0) {
    local_4 = 1.0;
   } else {
    metal::float2 _e120 = p_37;
    float _e121 = s_16;
    float _e122 = f_12;
    float _e125 = pineRow(_e120, _e121, _e122 + 1.0);
    local_4 = _e125;
   }
   float _e127 = local_4;
   a_15 = _e127;
   far_3 = metal::float3(0.115, 0.145, 0.2);
   near_2 = metal::float3(0.01, 0.015, 0.024);
   metal::float3 _e139 = far_3;
   metal::float3 _e140 = near_2;
   float _e142 = f_12;
   tree = metal::mix(_e139, _e140, metal::float3(0.18 + (_e142 * 0.2)));
   metal::float2 _e151 = uv_35;
   float _e153 = s_16;
   metal::float2 _e157 = uv_35;
   float _e159 = s_16;
   float _e164 = f_12;
   float _e170 = fbm2_(metal::float2((_e151.x * _e153) * 8.0, (_e157.y * _e159) * 17.0) + metal::float2(_e164 * 5.0), 4);
   metal::float2 _e174 = uv_35;
   float _e176 = s_16;
   metal::float2 _e180 = uv_35;
   float _e182 = s_16;
   float _e187 = noise2_(metal::float2((_e174.x * _e176) * 30.0, (_e180.y * _e182) * 30.0));
   load = metal::smoothstep(0.52, 0.7, _e170) * metal::smoothstep(0.35, 0.7, _e187);
   metal::float3 _e191 = tree;
   float _e196 = load;
   float _e200 = f_12;
   tree = _e191 + ((metal::float3(0.26, 0.31, 0.4) * _e196) * (0.12 + (0.09 * _e200)));
   metal::float2 _e205 = p_37;
   if (_e205.y < 0.0) {
    {
     metal::float2 _e209 = uv_35;
     float _e212 = f_12;
     metal::float2 _e215 = p_37;
     float _e219 = f_12;
     float _e225 = fbm2_(metal::float2(_e209.x * (3.0 + _e212), (_e215.y * 22.0) + (_e219 * 4.0)), 4);
     drift = _e225;
     float _e235 = drift;
     float _e239 = f_12;
     tree = metal::mix(metal::float3(0.15, 0.18, 0.24), metal::float3(0.245, 0.29, 0.37), metal::float3(_e235)) * (0.95 - (_e239 * 0.05));
    }
   }
   metal::float3 _e244 = c_16;
   metal::float3 _e245 = tree;
   float _e246 = a_15;
   c_16 = metal::mix(_e244, _e245, metal::float3(_e246));
   metal::float3 _e249 = c_16;
   metal::float2 _e257 = p_37;
   float _e263 = f_12;
   float _e268 = fogy;
   c_16 = metal::mix(_e249, metal::float3(0.15, 0.18, 0.235), metal::float3((metal::smoothstep(0.1, -0.03, metal::abs(_e257.y)) * (0.3 - (0.05 * _e263))) * (0.5 + _e268)));
  }
 }
 uint2 loop_bound_27 = uint2(4294967295u);
 bool loop_init_27 = true;
 while(true) {
  if (metal::all(loop_bound_27 == uint2(0u))) { break; }
  loop_bound_27 -= uint2(loop_bound_27.y == 0u, 1u);
  if (!loop_init_27) {
   int _e279 = k_10;
   k_10 = as_type<int>(as_type<uint>(_e279) + as_type<uint>(1));
  }
  loop_init_27 = false;
  int _e275 = k_10;
  if (!((_e275 < 7))) {
   break;
  }
  {
   int _e282 = k_10;
   f_13 = static_cast<float>(_e282);
   float _e287 = f_13;
   s_17 = 26.0 / (1.0 + (_e287 * 0.75));
   metal::float2 _e293 = uv_35;
   float _e294 = s_17;
   q_11 = _e293 * _e294;
   metal::float2 _e298 = q_11;
   Scene _e300 = u;
   float _e305 = f_13;
   float _e311 = f_13;
   q_11.y = _e298.y + ((_e300.frame.z * (0.85 + (0.16 * _e305))) * (1.0 + (0.12 * _e311)));
   metal::float2 _e317 = q_11;
   Scene _e319 = u;
   metal::float2 _e324 = q_11;
   float _e328 = f_13;
   q_11.x = _e317.x + ((_e319.frame.z * 0.28) + (metal::sin((_e324.y * 0.33) + _e328) * 0.55));
   metal::float2 _e335 = q_11;
   id_10 = metal::floor(_e335);
   metal::float2 _e338 = id_10;
   float _e339 = f_13;
   metal::float2 _e344 = hash22_(_e338 + metal::float2(_e339 * 23.0));
   h_12 = _e344;
   metal::float2 _e346 = q_11;
   metal::float2 _e352 = h_12;
   d_13 = (metal::fract(_e346) - metal::float2(0.22)) - (0.56 * _e352);
   metal::float2 _e357 = d_13;
   Scene _e360 = u;
   metal::float2 _e365 = h_12;
   d_13.x = _e357.x + (0.06 * metal::sin((_e360.frame.z * 1.6) + (_e365.y * 30.0)));
   metal::float2 _e375 = h_12;
   metal::float2 _e378 = h_12;
   r_11 = 0.03 + ((0.085 * _e375.x) * _e378.x);
   float _e387 = f_13;
   soft_1 = 0.35 + (0.65 * metal::smoothstep(2.0, 6.0, _e387));
   float _e392 = r_11;
   float _e394 = soft_1;
   float _e397 = r_11;
   float _e399 = soft_1;
   metal::float2 _e402 = d_13;
   metal::float2 _e410 = id_10;
   float _e413 = f_13;
   float _e416 = hash2_((_e410 * 1.7) + metal::float2(_e413));
   flake = metal::smoothstep(_e392 * (1.0 + _e394), _e397 * (1.0 - _e399), metal::length(_e402 * metal::float2(1.0, 0.86))) * metal::step(0.62, _e416);
   metal::float3 _e420 = c_16;
   float _e425 = flake;
   float _e429 = f_13;
   c_16 = _e420 + ((metal::float3(0.3, 0.34, 0.42) * _e425) * (0.75 - (0.08 * _e429)));
  }
 }
 metal::float3 _e434 = c_16;
 return _e434;
}

metal::float3 place(
 int which,
 metal::float2 uv_36,
 constant Scene& u,
 thread metal::float4& gl_FragCoord_1
) {
 int which_1 = {};
 metal::float2 uv_37 = {};
 which_1 = which;
 uv_37 = uv_36;
 int _e11 = which_1;
 if (_e11 == 0) {
  metal::float2 _e14 = uv_37;
  metal::float3 _e15 = night(_e14, u);
  return _e15;
 }
 int _e16 = which_1;
 if (_e16 == 1) {
  metal::float2 _e19 = uv_37;
  metal::float3 _e20 = rain(_e19, u);
  return _e20;
 }
 int _e21 = which_1;
 if (_e21 == 2) {
  metal::float2 _e24 = uv_37;
  metal::float3 _e25 = fire(_e24, u);
  return _e25;
 }
 int _e26 = which_1;
 if (_e26 == 3) {
  metal::float2 _e29 = uv_37;
  metal::float3 _e30 = love(_e29, u);
  return _e30;
 }
 int _e31 = which_1;
 if (_e31 == 4) {
  metal::float2 _e34 = uv_37;
  metal::float3 _e36 = sea(_e34, 0.0, u);
  return _e36;
 }
 int _e37 = which_1;
 if (_e37 == 5) {
  metal::float2 _e40 = uv_37;
  metal::float3 _e41 = sunrise(_e40, u, gl_FragCoord_1);
  return _e41;
 }
 int _e42 = which_1;
 if (_e42 == 6) {
  metal::float2 _e45 = uv_37;
  metal::float3 _e46 = city(_e45, u);
  return _e46;
 }
 int _e47 = which_1;
 if (_e47 == 7) {
  metal::float2 _e50 = uv_37;
  metal::float3 _e51 = concert(_e50, u);
  return _e51;
 }
 int _e52 = which_1;
 if (_e52 == 8) {
  metal::float2 _e55 = uv_37;
  metal::float3 _e56 = snow(_e55, u);
  return _e56;
 }
 metal::float2 _e57 = uv_37;
 metal::float3 _e59 = sea(_e57, 1.0, u);
 return _e59;
}

float exposure(
 int which_2
) {
 int which_3 = {};
 which_3 = which_2;
 int _e9 = which_3;
 if (_e9 == 0) {
  return 1.6;
 }
 int _e13 = which_3;
 if (_e13 == 1) {
  return 1.25;
 }
 int _e17 = which_3;
 if (_e17 == 2) {
  return 0.8;
 }
 int _e21 = which_3;
 if (_e21 == 3) {
  return 0.85;
 }
 int _e25 = which_3;
 if (_e25 == 4) {
  return 0.46;
 }
 int _e29 = which_3;
 if (_e29 == 5) {
  return 0.5;
 }
 int _e33 = which_3;
 if (_e33 == 6) {
  return 1.35;
 }
 int _e37 = which_3;
 if (_e37 == 7) {
  return 0.95;
 }
 int _e41 = which_3;
 if (_e41 == 8) {
  return 0.62;
 }
 return 1.15;
}

metal::float3 film(
 metal::float3 x_9
) {
 metal::float3 x_10 = {};
 float grey = {};
 x_10 = x_9;
 metal::float3 _e9 = x_10;
 metal::float3 _e11 = x_10;
 metal::float3 _e17 = x_10;
 metal::float3 _e19 = x_10;
 x_10 = metal::clamp((_e9 * ((2.51 * _e11) + metal::float3(0.03))) / ((_e17 * ((2.43 * _e19) + metal::float3(0.59))) + metal::float3(0.14)), metal::float3(0.0), metal::float3(1.0));
 metal::float3 _e34 = x_10;
 grey = metal::dot(_e34, metal::float3(0.2126, 0.7152, 0.0722));
 float _e41 = grey;
 metal::float3 _e43 = x_10;
 return metal::clamp(metal::mix(metal::float3(_e41), _e43, metal::float3(1.16)), metal::float3(0.0), metal::float3(1.0));
}

int naga_f2i32(float value) {
 return static_cast<int>(metal::clamp(value, -2147483600.0, 2147483500.0));
}

void main_1(
 thread metal::float4& outColor,
 constant Scene& u,
 thread metal::float4& gl_FragCoord_1
) {
 metal::float2 uv_38 = {};
 int a_16 = {};
 int b_4 = {};
 float k_11 = {};
 metal::float3 c_17 = metal::float3(0.0);
 metal::float4 _e7 = gl_FragCoord_1;
 Scene _e10 = u;
 Scene _e15 = u;
 uv_38 = (_e7.xy - (0.5 * _e10.frame.xy)) / metal::float2(_e15.frame.y);
 metal::float2 _e22 = uv_38;
 uv_38.y = -(_e22.y);
 Scene _e25 = u;
 a_16 = naga_f2i32(_e25.pick.x + 0.5);
 Scene _e32 = u;
 b_4 = naga_f2i32(_e32.pick.y + 0.5);
 Scene _e39 = u;
 k_11 = _e39.pick.z;
 float _e46 = k_11;
 if (_e46 < 0.999) {
  metal::float3 _e49 = c_17;
  int _e50 = a_16;
  metal::float2 _e51 = uv_38;
  metal::float3 _e52 = place(_e50, _e51, u, gl_FragCoord_1);
  int _e53 = a_16;
  float _e54 = exposure(_e53);
  float _e57 = k_11;
  c_17 = _e49 + ((_e52 * _e54) * (1.0 - _e57));
 }
 float _e61 = k_11;
 if (_e61 > 0.001) {
  metal::float3 _e64 = c_17;
  int _e65 = b_4;
  metal::float2 _e66 = uv_38;
  metal::float3 _e67 = place(_e65, _e66, u, gl_FragCoord_1);
  int _e68 = b_4;
  float _e69 = exposure(_e68);
  float _e71 = k_11;
  c_17 = _e64 + ((_e67 * _e69) * _e71);
 }
 metal::float3 _e74 = c_17;
 metal::float3 _e75 = film(_e74);
 c_17 = _e75;
 metal::float3 _e76 = c_17;
 c_17 = metal::pow(_e76, metal::float3(0.45454544));
 metal::float3 _e82 = c_17;
 metal::float3 _e83 = c_17;
 metal::float3 _e84 = c_17;
 metal::float3 _e88 = c_17;
 c_17 = metal::mix(_e82, (_e83 * _e84) * (metal::float3(3.0) - (2.0 * _e88)), metal::float3(0.55));
 metal::float3 _e96 = c_17;
 metal::float2 _e101 = uv_38;
 c_17 = _e96 * (1.0 - (0.32 * metal::smoothstep(0.45, 1.05, metal::length(_e101 * metal::float2(0.85, 1.05)))));
 metal::float3 _e111 = c_17;
 metal::float4 _e112 = gl_FragCoord_1;
 Scene _e114 = u;
 float _e124 = hash2_(_e112.xy + metal::float2(metal::fract(_e114.frame.z * 7.13) * 419.0));
 c_17 = _e111 + metal::float3((_e124 - 0.5) * 0.022);
 metal::float3 _e131 = c_17;
 outColor = metal::float4(_e131.x, _e131.y, _e131.z, 1.0);
 return;
}

struct main_Input {
};
struct main_Output {
 metal::float4 outColor [[color(0)]];
};
fragment main_Output main_(
  metal::float4 gl_FragCoord [[position]]
, constant Scene& u [[buffer(0)]]
) {
 metal::float4 outColor = {};
 metal::float4 gl_FragCoord_1 = {};
 gl_FragCoord_1 = gl_FragCoord;
 main_1(outColor, u, gl_FragCoord_1);
 metal::float4 _e10 = outColor;
 const auto _tmp = FragmentOutput {_e10};
 return main_Output { _tmp.outColor };
}

struct NoctaCorner { metal::float4 position [[position]]; };
vertex NoctaCorner noctaScreen(metal::uint id [[vertex_id]]) {
 metal::float2 corner = metal::float2(float((id << 1) & 2), float(id & 2));
 return NoctaCorner { metal::float4(corner * 2.0 - 1.0, 0.0, 1.0) };
}

"""#
}
