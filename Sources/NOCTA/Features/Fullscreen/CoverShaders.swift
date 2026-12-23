// Generated from Scripts/Shaders/covers.frag the same way as SceneShaders.swift. Edit that file, not this one.
enum CoverShaders {
    static let source = #"""
// language: metal2.0
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct Cover {
 metal::float4 uFrame;
 metal::float4 uState;
 metal::float4 uTone;
 metal::float4 uTone2_;
};
struct FragmentOutput {
 metal::float4 outColor;
};
constant metal::float2 GRID = metal::float2(96.0, 54.0);

float hash(
 float n
) {
 float n_1 = {};
 n_1 = n;
 float _e16 = n_1;
 return metal::fract(metal::sin(_e16 * 12.9898) * 43758.547);
}

float ss(
 float x
) {
 float x_1 = {};
 x_1 = x;
 float _e16 = x_1;
 x_1 = metal::clamp(_e16, 0.0, 1.0);
 float _e20 = x_1;
 float _e21 = x_1;
 float _e25 = x_1;
 return (_e20 * _e21) * (3.0 - (2.0 * _e25));
}

metal::float2 fill(
 metal::float2 p,
 constant Cover& global
) {
 metal::float2 p_1 = {};
 float a = {};
 metal::float2 q = {};
 p_1 = p;
 metal::float4 _e16 = global.uFrame;
 metal::float4 _e18 = global.uFrame;
 a = _e16.x / _e18.y;
 metal::float2 _e22 = p_1;
 q = _e22 - metal::float2(0.5);
 float _e27 = a;
 if (_e27 > 1.0) {
  metal::float2 _e31 = q;
  float _e33 = a;
  q.y = _e31.y / _e33;
 } else {
  metal::float2 _e36 = q;
  float _e38 = a;
  q.x = _e36.x * _e38;
 }
 metal::float2 _e40 = q;
 metal::float2 _e45 = q;
 return metal::float2(_e40.x + 0.5, 0.5 - _e45.y);
}

metal::float3 blank(
 metal::float2 p_2,
 constant Cover& global
) {
 metal::float2 p_3 = {};
 p_3 = p_2;
 metal::float4 _e16 = global.uTone;
 metal::float4 _e20 = global.uTone2_;
 metal::float2 _e24 = p_3;
 metal::float2 _e27 = p_3;
 metal::float4 _e31 = global.uFrame;
 return metal::mix(_e16.xyz * 0.55, _e20.xyz * 0.35, metal::float3(metal::clamp(_e24.y + (0.3 * metal::sin((_e27.x * 3.0) + (_e31.z * 0.2))), 0.0, 1.0)));
}

metal::float3 oldAt(
 metal::float2 p_4,
 float lod,
 constant Cover& global,
 metal::texture2d<float, metal::access::sample> tOld,
 metal::sampler smooth
) {
 metal::float2 p_5 = {};
 float lod_1 = {};
 metal::float3 local = {};
 p_5 = p_4;
 lod_1 = lod;
 metal::float4 _e18 = global.uState;
 if (_e18.z > 0.5) {
  metal::float2 _e23 = p_5;
  metal::float2 _e24 = fill(_e23, global);
  float _e25 = lod_1;
  metal::float4 _e26 = tOld.sample(smooth, _e24, metal::level(_e25));
  local = _e26.xyz;
 } else {
  metal::float2 _e28 = p_5;
  metal::float3 _e29 = blank(_e28, global);
  local = _e29;
 }
 metal::float3 _e31 = local;
 return _e31;
}

metal::float3 newAt(
 metal::float2 p_6,
 float lod_2,
 constant Cover& global,
 metal::texture2d<float, metal::access::sample> tNew,
 metal::sampler smooth
) {
 metal::float2 p_7 = {};
 float lod_3 = {};
 metal::float3 local_1 = {};
 p_7 = p_6;
 lod_3 = lod_2;
 metal::float4 _e18 = global.uState;
 if (_e18.w > 0.5) {
  metal::float2 _e23 = p_7;
  metal::float2 _e24 = fill(_e23, global);
  float _e25 = lod_3;
  metal::float4 _e26 = tNew.sample(smooth, _e24, metal::level(_e25));
  local_1 = _e26.xyz;
 } else {
  metal::float2 _e28 = p_7;
  metal::float3 _e29 = blank(_e28, global);
  local_1 = _e29;
 }
 metal::float3 _e31 = local_1;
 return _e31;
}

metal::float4 cell(
 metal::float2 id,
 constant Cover& global,
 metal::texture2d<float, metal::access::sample> tOld,
 metal::texture2d<float, metal::access::sample> tNew,
 metal::sampler smooth
) {
 metal::float2 id_1 = {};
 metal::float2 p_8 = {};
 float k = {};
 id_1 = id;
 metal::float2 _e16 = id_1;
 p_8 = (_e16 + metal::float2(0.5)) / GRID;
 metal::float4 _e22 = global.uState;
 if (_e22.x > 3.4) {
  metal::float2 _e26 = p_8;
  metal::float3 _e28 = newAt(_e26, 2.6, global, tNew, smooth);
  return metal::float4(_e28.x, _e28.y, _e28.z, 0.0);
 }
 metal::float4 _e34 = global.uState;
 metal::float2 _e36 = id_1;
 metal::float2 _e45 = id_1;
 metal::float2 _e47 = id_1;
 float _e54 = hash(_e45.x + (_e47.y * 96.0));
 float _e60 = ss(((_e34.x - ((_e36.x / 96.0) * 0.9)) - (_e54 * 0.5)) / 1.1);
 k = _e60;
 metal::float2 _e62 = p_8;
 metal::float3 _e64 = oldAt(_e62, 2.6, global, tOld, smooth);
 metal::float2 _e65 = p_8;
 metal::float3 _e67 = newAt(_e65, 2.6, global, tNew, smooth);
 float _e68 = k;
 metal::float3 _e70 = metal::mix(_e64, _e67, metal::float3(_e68));
 float _e71 = k;
 return metal::float4(_e70.x, _e70.y, _e70.z, metal::sin(_e71 * 3.14159));
}

float light(
 metal::float3 c
) {
 metal::float3 c_1 = {};
 c_1 = c;
 metal::float3 _e16 = c_1;
 return metal::dot(_e16, metal::float3(0.299, 0.587, 0.114));
}

metal::float3 motion(
 metal::float2 p_9,
 constant Cover& global,
 metal::texture2d<float, metal::access::sample> tOld,
 metal::texture2d<float, metal::access::sample> tNew,
 metal::sampler smooth
) {
 metal::float2 p_10 = {};
 float z = {};
 float r = {};
 metal::float2 q_1 = {};
 float a_1 = {};
 float melt = {};
 float local_2 = {};
 metal::float3 fresh = {};
 metal::float2 w = {};
 float swirl = {};
 float s = {};
 float sweep = {};
 p_10 = p_9;
 metal::float4 _e18 = global.uFrame;
 metal::float4 _e26 = global.uFrame;
 z = (1.16 + (0.04 * metal::sin(_e18.z * 0.13))) + (0.012 * _e26.w);
 metal::float4 _e32 = global.uFrame;
 r = 0.019 * metal::sin(_e32.z * 0.07);
 metal::float2 _e39 = p_10;
 q_1 = _e39 - metal::float2(0.5);
 metal::float4 _e44 = global.uFrame;
 metal::float4 _e46 = global.uFrame;
 a_1 = _e44.x / _e46.y;
 metal::float2 _e51 = q_1;
 float _e53 = a_1;
 q_1.x = _e51.x * _e53;
 float _e55 = r;
 metal::float2 _e57 = q_1;
 float _e60 = r;
 metal::float2 _e62 = q_1;
 float _e66 = r;
 metal::float2 _e68 = q_1;
 float _e71 = r;
 metal::float2 _e73 = q_1;
 q_1 = metal::float2((metal::cos(_e55) * _e57.x) - (metal::sin(_e60) * _e62.y), (metal::sin(_e66) * _e68.x) + (metal::cos(_e71) * _e73.y));
 metal::float2 _e79 = q_1;
 float _e81 = a_1;
 q_1.x = _e79.x / _e81;
 metal::float2 _e83 = q_1;
 float _e84 = z;
 metal::float4 _e91 = global.uFrame;
 metal::float4 _e98 = global.uFrame;
 q_1 = ((_e83 / metal::float2(_e84)) + metal::float2(0.5)) - metal::float2(0.024 * metal::sin(_e91.z * 0.11), 0.026 * metal::cos(_e98.z * 0.09));
 metal::float4 _e106 = global.uState;
 float _e110 = ss(_e106.x / 2.0);
 melt = _e110;
 metal::float2 _e112 = q_1;
 metal::float4 _e113 = global.uState;
 if (_e113.x < 2.6) {
  float _e119 = melt;
  local_2 = 5.0 * (1.0 - _e119);
 } else {
  local_2 = 0.0;
 }
 float _e124 = local_2;
 metal::float3 _e125 = newAt(_e112, _e124, global, tNew, smooth);
 fresh = _e125;
 metal::float3 _e127 = fresh;
 metal::float3 _e129 = fresh;
 metal::float2 _e132 = p_10;
 metal::float4 _e143 = global.uFrame;
 metal::float4 _e150 = global.uFrame;
 metal::float3 _e159 = newAt((((_e132 - metal::float2(0.5)) / metal::float2(1.4)) + metal::float2(0.5)) + metal::float2(0.034 * metal::sin(_e143.z * 0.08), 0.03 * metal::sin(_e150.z * 0.12)), 5.5, global, tNew, smooth);
 fresh = _e127 + (((metal::float3(1.0) - _e129) * _e159) * 0.35);
 metal::float4 _e164 = global.uState;
 if (_e164.x < 2.6) {
  {
   metal::float2 _e168 = p_10;
   metal::float4 _e172 = global.uFrame;
   metal::float2 _e178 = p_10;
   metal::float4 _e182 = global.uFrame;
   float _e189 = melt;
   w = (metal::float2(metal::sin((_e168.y * 7.0) + (_e172.z * 1.3)), metal::cos((_e178.x * 6.0) - _e182.z)) * 0.05) * _e189;
   metal::float2 _e192 = q_1;
   float _e198 = melt;
   metal::float2 _e206 = w;
   float _e209 = melt;
   metal::float3 _e211 = oldAt((((_e192 - metal::float2(0.5)) / metal::float2(1.0 + (0.3 * _e198))) + metal::float2(0.5)) + _e206, 5.5 * _e209, global, tOld, smooth);
   metal::float3 _e212 = fresh;
   metal::float4 _e213 = global.uState;
   float _e219 = ss((_e213.x - 0.25) / 1.9);
   fresh = metal::mix(_e211, _e212, metal::float3(_e219));
   metal::float4 _e223 = global.uState;
   swirl = metal::sin(metal::min(1.0, _e223.x / 2.6) * 3.14159);
   metal::float2 _e234 = p_10;
   metal::float4 _e239 = global.uState;
   metal::float4 _e244 = global.uState;
   metal::float4 _e255 = global.uState;
   s = 0.5 + (0.5 * metal::sin((metal::length((_e234 - metal::float2(0.5)) - (0.2 * metal::float2(metal::cos(_e239.x * 1.3), metal::sin(_e244.x * 1.1)))) * 9.0) - (_e255.x * 3.0)));
   metal::float3 _e264 = fresh;
   metal::float4 _e265 = global.uTone;
   metal::float4 _e267 = global.uTone2_;
   float _e269 = s;
   float _e273 = swirl;
   fresh = metal::mix(_e264, metal::mix(_e265.xyz, _e267.xyz, metal::float3(_e269)), metal::float3(0.42 * _e273));
  }
 }
 metal::float4 _e277 = global.uFrame;
 sweep = (metal::fract(_e277.z * 0.045) * 1.8) - 0.4;
 metal::float3 _e287 = fresh;
 metal::float2 _e289 = p_10;
 metal::float2 _e291 = p_10;
 float _e296 = sweep;
 return _e287 + metal::float3(0.05 * metal::exp(-(metal::pow(((_e289.x + (_e291.y * 0.2)) - _e296) * 5.0, 2.0))));
}

void main_1(
 thread metal::float4& outColor,
 constant Cover& global,
 metal::texture2d<float, metal::access::sample> tOld,
 metal::texture2d<float, metal::access::sample> tNew,
 metal::texture2d<float, metal::access::sample> tGlyphs,
 metal::sampler smooth,
 thread metal::float4& gl_FragCoord_1
) {
 metal::float2 px = {};
 metal::float2 p_11 = {};
 metal::float2 size = {};
 metal::float3 c_2 = metal::float3(0.0);
 metal::float2 at = {};
 int j = -1;
 int i = {};
 metal::float2 id_2 = {};
 metal::float4 k_1 = {};
 float wobble = {};
 float r_1 = {};
 metal::float2 o = {};
 metal::float2 id_3 = {};
 metal::float2 f = {};
 metal::float4 k_2 = {};
 float l = {};
 float h = {};
 float t = {};
 float g = {};
 float ink = {};
 metal::float2 id_4 = {};
 metal::float2 f_1 = {};
 metal::float4 k_3 = {};
 float h_1 = {};
 float w_1 = {};
 metal::float2 e = {};
 float d1_ = {};
 metal::float2 e2_ = {};
 float d2_ = {};
 metal::float3 thread_ = {};
 metal::float4 _e15 = gl_FragCoord_1;
 px = _e15.xy;
 metal::float4 _e19 = global.uFrame;
 metal::float2 _e21 = px;
 px.y = _e19.y - _e21.y;
 metal::float2 _e24 = px;
 metal::float4 _e25 = global.uFrame;
 p_11 = _e24 / _e25.xy;
 metal::float4 _e29 = global.uFrame;
 size = _e29.xy / GRID;
 metal::float4 _e36 = global.uState;
 metal::float4 _e40 = global.uState;
 metal::float4 _e44 = global.uState;
 if ((_e36.y < 0.5) || ((_e40.y > 2.5) && (_e44.y < 3.5))) {
  {
   metal::float2 _e50 = p_11;
   metal::float3 _e51 = motion(_e50, global, tOld, tNew, smooth);
   c_2 = _e51;
   metal::float4 _e52 = global.uState;
   if (_e52.y > 1.0) {
    metal::float3 _e56 = c_2;
    c_2 = _e56 * 0.65;
   }
  }
 } else {
  metal::float4 _e59 = global.uState;
  if (_e59.y < 1.5) {
   {
    metal::float2 _e63 = px;
    metal::float2 _e64 = size;
    at = metal::floor(_e63 / _e64);
    uint2 loop_bound = uint2(4294967295u);
    bool loop_init = true;
    while(true) {
     if (metal::all(loop_bound == uint2(0u))) { break; }
     loop_bound -= uint2(loop_bound.y == 0u, 1u);
     if (!loop_init) {
      int _e75 = j;
      j = as_type<int>(as_type<uint>(_e75) + as_type<uint>(1));
     }
     loop_init = false;
     int _e71 = j;
     if (!((_e71 <= 1))) {
      break;
     }
     i = -1;
     uint2 loop_bound_1 = uint2(4294967295u);
     bool loop_init_1 = true;
     while(true) {
      if (metal::all(loop_bound_1 == uint2(0u))) { break; }
      loop_bound_1 -= uint2(loop_bound_1.y == 0u, 1u);
      if (!loop_init_1) {
       int _e85 = i;
       i = as_type<int>(as_type<uint>(_e85) + as_type<uint>(1));
      }
      loop_init_1 = false;
      int _e81 = i;
      if (!((_e81 <= 1))) {
       break;
      }
      {
       metal::float2 _e88 = at;
       int _e89 = i;
       int _e91 = j;
       id_2 = _e88 + metal::float2(static_cast<float>(_e89), static_cast<float>(_e91));
       metal::float2 _e96 = id_2;
       metal::float2 _e100 = id_2;
       metal::float2 _e105 = id_2;
       metal::float2 _e112 = id_2;
       if ((((_e96.x < 0.0) || (_e100.y < 0.0)) || (_e105.x >= 96.0)) || (_e112.y >= 54.0)) {
        continue;
       }
       metal::float2 _e119 = id_2;
       metal::float4 _e120 = cell(_e119, global, tOld, tNew, smooth);
       k_1 = _e120;
       metal::float4 _e122 = global.uFrame;
       metal::float2 _e126 = id_2;
       metal::float2 _e131 = id_2;
       wobble = metal::sin(((_e122.z * 1.4) + (_e126.x * 0.35)) + (_e131.y * 0.27));
       metal::float2 _e138 = size;
       metal::float2 _e140 = size;
       metal::float4 _e147 = k_1;
       float _e149 = light(_e147.xyz);
       float _e155 = wobble;
       metal::float4 _e159 = global.uFrame;
       metal::float4 _e164 = k_1;
       r_1 = ((metal::min(_e138.x, _e140.y) * 0.52) * (0.22 + (0.78 * _e149))) * (((1.0 + (0.16 * _e155)) + (0.4 * _e159.w)) + (0.7 * _e164.w));
       metal::float2 _e170 = id_2;
       float _e174 = wobble;
       float _e177 = wobble;
       metal::float4 _e182 = k_1;
       metal::float4 _e186 = global.uFrame;
       metal::float2 _e190 = id_2;
       metal::float2 _e195 = id_2;
       metal::float4 _e199 = global.uFrame;
       metal::float2 _e203 = id_2;
       metal::float2 _e208 = id_2;
       metal::float2 _e215 = size;
       o = (((_e170 + metal::float2(0.5)) + metal::float2(_e174 * 0.12, _e177 * 0.1)) + ((_e182.w * 0.9) * metal::float2(metal::sin(((_e186.z * 7.0) + (_e190.y * 31.0)) + _e195.x), metal::cos(((_e199.z * 6.0) + (_e203.x * 17.0)) + _e208.y)))) * _e215;
       metal::float3 _e218 = c_2;
       metal::float4 _e219 = k_1;
       float _e221 = r_1;
       float _e224 = r_1;
       metal::float2 _e227 = px;
       metal::float2 _e228 = o;
       c_2 = metal::mix(_e218, _e219.xyz, metal::float3(metal::smoothstep(_e221 + 0.75, _e224 - 0.75, metal::distance(_e227, _e228))));
      }
     }
    }
   }
  } else {
   metal::float4 _e233 = global.uState;
   if (_e233.y < 2.5) {
    {
     metal::float2 _e237 = px;
     metal::float2 _e238 = size;
     id_3 = metal::floor(_e237 / _e238);
     metal::float2 _e242 = px;
     metal::float2 _e243 = size;
     f = metal::fract(_e242 / _e243);
     metal::float2 _e247 = id_3;
     metal::float4 _e248 = cell(_e247, global, tOld, tNew, smooth);
     k_2 = _e248;
     metal::float4 _e250 = k_2;
     float _e252 = light(_e250.xyz);
     l = _e252;
     metal::float2 _e254 = id_3;
     metal::float2 _e258 = id_3;
     float _e263 = hash((_e254.y * 131.0) + (_e258.x * 17.0));
     h = _e263;
     metal::float4 _e265 = global.uFrame;
     t = metal::floor(_e265.z * 14.0) / 14.0;
     metal::float4 _e274 = k_2;
     if (_e274.w > 0.05) {
      float _e278 = h;
      float _e281 = t;
      float _e284 = (_e278 * 100.0) + (_e281 * 22.0);
      g = metal::floor(_e284 - (metal::floor(_e284 / 20.0) * 20.0));
     } else {
      float _e291 = h;
      float _e294 = t;
      float _e297 = h;
      float _e301 = metal::floor((_e294 * 2.0) + (_e297 * 8.0));
      if ((_e291 > 0.5) && ((_e301 - (metal::floor(_e301 / 6.0) * 6.0)) < 0.5)) {
       float _e311 = h;
       float _e313 = _e311 * 100.0;
       g = 8.0 + metal::floor(_e313 - (metal::floor(_e313 / 12.0) * 12.0));
      } else {
       float _e322 = l;
       g = metal::min(7.0, metal::floor(_e322 * 8.0));
      }
     }
     float _e327 = g;
     metal::float2 _e328 = f;
     metal::float2 _e334 = f;
     metal::float4 _e339 = tGlyphs.sample(smooth, metal::float2((_e327 + _e328.x) / 20.0, 1.0 - _e334.y), metal::level(0.5));
     ink = _e339.w;
     metal::float4 _e344 = k_2;
     metal::float4 _e347 = k_2;
     float _e353 = ink;
     float _e358 = l;
     metal::float4 _e362 = global.uFrame;
     float _e369 = l;
     metal::float4 _e370 = k_2;
     c_2 = ((metal::min(metal::float3(1.0), _e344.xyz + metal::float3(0.4 * _e347.w)) * _e353) * metal::min(1.0, (0.55 + (0.45 * _e358)) + (0.3 * _e362.w))) * metal::step(0.08, metal::max(_e369, _e370.w));
    }
   } else {
    {
     metal::float2 _e375 = px;
     metal::float2 _e376 = size;
     id_4 = metal::floor(_e375 / _e376);
     metal::float2 _e380 = px;
     metal::float2 _e381 = size;
     metal::float2 _e387 = size;
     f_1 = (metal::fract(_e380 / _e381) - metal::float2(0.5)) * _e387;
     metal::float2 _e390 = id_4;
     metal::float4 _e391 = cell(_e390, global, tOld, tNew, smooth);
     k_3 = _e391;
     metal::float2 _e393 = id_4;
     metal::float2 _e397 = id_4;
     float _e402 = hash((_e393.y * 97.0) + (_e397.x * 13.0));
     h_1 = _e402;
     metal::float2 _e404 = size;
     metal::float2 _e406 = size;
     w_1 = metal::min(_e404.x, _e406.y) * 0.125;
     metal::float2 _e413 = f_1;
     metal::float4 _e415 = k_3;
     metal::float2 _e417 = size;
     float _e422 = h_1;
     f_1.y = _e413.y - (((_e415.w * _e417.y) * 0.35) * (_e422 - 0.5));
     metal::float2 _e427 = size;
     e = _e427 * 0.3;
     metal::float2 _e431 = f_1;
     metal::float2 _e432 = e;
     metal::float2 _e433 = f_1;
     metal::float2 _e434 = e;
     metal::float2 _e436 = e;
     metal::float2 _e437 = e;
     d1_ = metal::length(_e431 - (_e432 * metal::clamp(metal::dot(_e433, _e434) / metal::dot(_e436, _e437), -1.0, 1.0)));
     metal::float2 _e448 = e;
     metal::float2 _e450 = e;
     e2_ = metal::float2(_e448.x, -(_e450.y));
     metal::float2 _e455 = f_1;
     metal::float2 _e456 = e2_;
     metal::float2 _e457 = f_1;
     metal::float2 _e458 = e2_;
     metal::float2 _e460 = e2_;
     metal::float2 _e461 = e2_;
     d2_ = metal::length(_e455 - (_e456 * metal::clamp(metal::dot(_e457, _e458) / metal::dot(_e460, _e461), -1.0, 1.0)));
     metal::float4 _e472 = k_3;
     float _e476 = h_1;
     metal::float4 _e480 = k_3;
     metal::float4 _e485 = global.uFrame;
     thread_ = _e472.xyz * (((0.88 + (0.2 * _e476)) + (0.25 * _e480.w)) + (0.1 * _e485.w));
     c_2 = metal::float3(0.08, 0.075, 0.07);
     metal::float3 _e495 = c_2;
     metal::float3 _e496 = thread_;
     float _e501 = d1_;
     float _e503 = w_1;
     float _e507 = w_1;
     float _e510 = w_1;
     float _e513 = d1_;
     c_2 = metal::mix(_e495, (_e496 * 0.72) * (1.25 - ((0.5 * _e501) / _e503)), metal::float3(metal::smoothstep(_e507 + 0.6, _e510 - 0.6, _e513)));
     metal::float3 _e517 = c_2;
     metal::float3 _e518 = thread_;
     float _e521 = d2_;
     float _e523 = w_1;
     float _e527 = w_1;
     float _e530 = w_1;
     float _e533 = d2_;
     c_2 = metal::mix(_e517, _e518 * (1.2 - ((0.45 * _e521) / _e523)), metal::float3(metal::smoothstep(_e527 + 0.6, _e530 - 0.6, _e533)));
    }
   }
  }
 }
 metal::float3 _e537 = c_2;
 outColor = metal::float4(_e537.x, _e537.y, _e537.z, 1.0);
 return;
}

struct main_Input {
};
struct main_Output {
 metal::float4 outColor [[color(0)]];
};
fragment main_Output main_(
  metal::float4 gl_FragCoord [[position]]
, constant Cover& global [[buffer(0)]]
, metal::texture2d<float, metal::access::sample> tOld [[texture(0)]]
, metal::texture2d<float, metal::access::sample> tNew [[texture(1)]]
, metal::texture2d<float, metal::access::sample> tGlyphs [[texture(2)]]
, metal::sampler smooth [[sampler(0)]]
) {
 metal::float4 outColor = {};
 metal::float4 gl_FragCoord_1 = {};
 gl_FragCoord_1 = gl_FragCoord;
 main_1(outColor, global, tOld, tNew, tGlyphs, smooth, gl_FragCoord_1);
 metal::float4 _e23 = outColor;
 const auto _tmp = FragmentOutput {_e23};
 return main_Output { _tmp.outColor };
}

struct NoctaCorner { metal::float4 position [[position]]; };
vertex NoctaCorner noctaScreen(metal::uint id [[vertex_id]]) {
 metal::float2 corner = metal::float2(float((id << 1) & 2), float(id & 2));
 return NoctaCorner { metal::float4(corner * 2.0 - 1.0, 0.0, 1.0) };
}

"""#
}
