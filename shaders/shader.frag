#version 460 core
precision mediump float;

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize; // Pass size.width, size.height
uniform float uTime; // Pass your animated time

out vec4 fragColor; // Required output variable

vec3 palette (float t) {
  vec3 a = vec3(0.5, 0.5, 0.5);
  vec3 b = vec3(0.5, 0.5, 0.5);
  vec3 c = vec3(1.0, 1.0, 1.0);
  vec3 d = vec3(0.263, 0.416, 0.557);

  return a + b * cos(6.28318 * (c * t + d));
}

void main() {
  vec2 uv = (FlutterFragCoord().xy * 2.0 - uSize.xy) / uSize.y;
  uv.y = -uv.y; // This flips the coordinate system

  // store original coordinates, uv will be then modified
  vec2 uv0 = uv;

  vec3 finalColor = vec3(0.0);

  for(float i = 0.0; i < 4.0; i++){
    // spacial repetition with decimals introducing variability
    uv = fract(uv * 1.5) - 0.5; 

    // distance from the center of each repetition 
    // + exponantial variance from the canvas center
    float d = length(uv) * exp(-length(uv0));

    // use the palette func to produce multiple color smooth linear gradient
    vec3 color = palette(length(uv0) + i * .4 + uTime / 3);
    
    // introduce shapes + movement with time
    d = sin(d * 8 + uTime) / 8; 
    // abs() so the 'inside' of the circle shape isn't black
    // and gets the same fallout as the 'outside'
    d = abs(d); 

    // glow effect with x/d and some additional contrast with pow(1.2)
    d = pow(0.01 / d, 1.2);

    // bring color to the shapes
    finalColor += color * d;
  }

  // ... your logic ...
  fragColor = vec4(finalColor, 1.0);
}

