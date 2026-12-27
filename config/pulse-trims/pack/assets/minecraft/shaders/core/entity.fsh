#version 330

#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:globals.glsl>

uniform sampler2D Sampler0;

layout(std140) uniform PulseTrimsParams {
    vec4 pulseTiming;
    vec4 pulseSpatial;
    vec4 pulseShape;
    vec4 pulseDual;
    vec4 pulseEffects;
    vec4 pulseNoiseColor;
    vec4 pulseColor;
    vec4 glowColor;
    vec4 glowAdjust;
};

in float sphericalVertexDistance;
in float cylindricalVertexDistance;

#ifdef PER_FACE_LIGHTING
in vec4 vertexPerFaceColorBack;
in vec4 vertexPerFaceColorFront;
#else
in vec4 vertexColor;
#endif

in vec4 lightMapColor;
in vec4 overlayColor;
in vec2 texCoord0;

out vec4 fragColor;

float hash(vec2 p) {
    return fract(
        sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453
    );
}

float asymWarp(float t, float r) {
    return t < r
        ? 0.5 * t / r
        : 0.5 + 0.5 * (t - r) / (1.0 - r);
}

float waveformValue(
    float t,
    int mode,
    float expDecay,
    float gaussWidth,
    float squareDuty
) {
    if (mode == 1) {
        return 1.0 - abs(2.0 * t - 1.0);
    }

    if (mode == 2) {
        return t;
    }

    if (mode == 3) {
        return step(squareDuty, t);
    }

    if (mode == 4) {
        return max(0.0, sin(t * 6.283185307));
    }

    if (mode == 5) {
        return exp(-t * expDecay);
    }

    if (mode == 6) {
        return exp(-pow((t - 0.5) * gaussWidth, 2.0));
    }

    return 0.5 + 0.5 * sin(t * 6.283185307);
}

float rippleValue(int mode) {
    if (mode == 1) {
        return texCoord0.x;
    }

    if (mode == 2) {
        return length(texCoord0 - vec2(0.5));
    }

    if (mode == 3) {
        return texCoord0.x + texCoord0.y;
    }

    if (mode == 4) {
        return texCoord0.x - texCoord0.y;
    }

    if (mode == 5) {
        return atan(
            texCoord0.y - 0.5,
            texCoord0.x - 0.5
        ) / 6.283185307 + 0.5;
    }

    if (mode == 6) {
        return texCoord0.y;
    }

    return 0.0;
}

bool isTrim() {
    ivec2 texSize = textureSize(Sampler0, 0);
    vec2 texSizeF = vec2(texSize);

    vec4 colorTemp = texture(
        Sampler0,
        vec2(64.0 / texSizeF.x, 0.0 / texSizeF.y)
    );

    bool isTrimAtlas = (
        texture(
            Sampler0,
            vec2(70.0 / texSizeF.x, 5.0 / texSizeF.y)
        ) == vec4(0.0, 0.0, 0.0, 1.0)
    );

    bool isTrimAtlas2 = (
        texture(
            Sampler0,
            vec2(70.0 / texSizeF.x, 13.0 / texSizeF.y)
        ) == vec4(248.0 / 255.0, 0.0, 248.0 / 255.0, 1.0)
    );

    return texSize.x == 2048
        && mod(texSizeF.y, 1024.0) == 0.0
        && colorTemp.a != 1.0
        && isTrimAtlas
        && isTrimAtlas2;
}

vec4 applyPulse(vec4 color) {
    float time = GameTime;

    float jitter = pulseTiming.x;
    float speed = pulseTiming.y;
    float pulseCycles = pulseTiming.z;
    float pauseCycles = pulseTiming.w;

    int rippleMode = int(pulseSpatial.x + 0.5);
    float ripple = pulseSpatial.y;
    float asymmetry = pulseSpatial.z;
    float chroma = pulseSpatial.w;

    float chromaRatioG = pulseShape.x;
    float chromaRatioB = pulseShape.y;
    int waveform = int(pulseShape.z + 0.5);
    float curve = pulseShape.w;

    float dualAmp = pulseDual.x;
    float dualFreq = pulseDual.y;
    int dualWaveform = int(pulseDual.z + 0.5);
    float expDecay = pulseDual.w;

    float gaussWidth = pulseEffects.x;
    float squareDuty = pulseEffects.y;
    float eLight = pulseEffects.z;
    float pNoise = pulseEffects.w;

    float noiseSpeed = pulseNoiseColor.x;
    float darkFloor = pulseNoiseColor.y;

    // Pulse group timing.
    float baseCycle = time * speed / 6.283185307;
    float cycleIndex = floor(baseCycle);
    float groupLength = max(1.0, pulseCycles + pauseCycles);

    float groupCycle = mod(cycleIndex, groupLength);
    float groupGate =
        groupCycle < pulseCycles ? 1.0 : 0.0;

    // Stable per-texel interval jitter.
    vec2 texelCoord =
        floor(texCoord0 * vec2(textureSize(Sampler0, 0)));

    float jitterSeed = hash(texelCoord);

    float j =
        jitter > 0.0 && abs(speed) > 0.0001
            ? (jitterSeed - 0.5)
                * jitter
                * 6.283185307
                / abs(speed)
            : 0.0;

    // Spatial ripple and pulse phase.
    float angle =
        (time + j) * speed
        + rippleValue(rippleMode) * ripple;

    float phase = fract(angle / 6.283185307);

    float warped =
        abs(asymmetry - 0.5) > 0.001
            ? asymWarp(phase, asymmetry)
            : phase;

    float warpedG =
        chroma > 0.0
            ? fract(warped + chroma * chromaRatioG)
            : warped;

    float warpedB =
        chroma > 0.0
            ? fract(warped + chroma * chromaRatioB)
            : warped;

    float rawPulseR = waveformValue(
        warped,
        waveform,
        expDecay,
        gaussWidth,
        squareDuty
    );

    float rawPulseG =
        chroma > 0.0
            ? waveformValue(
                warpedG,
                waveform,
                expDecay,
                gaussWidth,
                squareDuty
            )
            : rawPulseR;

    float rawPulseB =
        chroma > 0.0
            ? waveformValue(
                warpedB,
                waveform,
                expDecay,
                gaussWidth,
                squareDuty
            )
            : rawPulseR;

    float pulseR = pow(rawPulseR, curve);
    float pulseG = pow(rawPulseG, curve);
    float pulseB = pow(rawPulseB, curve);

    // Secondary waveform modulation.
    if (dualAmp > 0.0) {
        float dualValue = waveformValue(
            (time + j) * dualFreq,
            dualWaveform,
            expDecay,
            gaussWidth,
            squareDuty
        );

        float dMod = 1.0 + dualAmp * dualValue;

        pulseR *= dMod;
        pulseG *= dMod;
        pulseB *= dMod;
    }

    // Environmental light modulation.
    #ifndef EMISSIVE
    float eMod =
        1.0 - eLight * (
            (lightMapColor.r
                + lightMapColor.g
                + lightMapColor.b) / 3.0
        );

    pulseR *= max(0.0, eMod);
    pulseG *= max(0.0, eMod);
    pulseB *= max(0.0, eMod);
    #endif

    // Animated noise.
    if (pNoise > 0.0) {
        float nv =
            pNoise
            * (hash(
                texelCoord + fract(time * noiseSpeed)
            ) - 0.5);

        pulseR = clamp(pulseR + nv, 0.0, 1.0);
        pulseG = clamp(pulseG + nv, 0.0, 1.0);
        pulseB = clamp(pulseB + nv, 0.0, 1.0);
    }

    // Pulse group gate.
    pulseR *= groupGate;
    pulseG *= groupGate;
    pulseB *= groupGate;

    // Dark floor.
    #ifndef EMISSIVE
    vec4 litColor =
        darkFloor > 0.0
            ? max(
                color * lightMapColor,
                color * darkFloor
            )
            : color * lightMapColor;
    #else
    vec4 litColor = color;
    #endif

    // Pulse tint and boost.
    vec4 brightColor = vec4(
        color.rgb
            * vec3(
                pulseNoiseColor.z,
                pulseNoiseColor.w,
                pulseColor.x
            )
            * pulseColor.y,
        color.a
    );

    float sat = pulseColor.z;

    if (sat != 1.0) {
        vec3 gray = vec3(
            dot(
                brightColor.rgb,
                vec3(0.299, 0.587, 0.114)
            )
        );

        brightColor.rgb =
            mix(gray, brightColor.rgb, sat);
    }

    float hue = pulseColor.w;

    if (hue != 0.0) {
        float ha = hue * 0.017453292;
        float c = cos(ha);
        float s = sin(ha);

        brightColor.rgb *= mat3(
            vec3(
                0.299+0.701*c+0.168*s,
                0.587-0.587*c+0.330*s,
                0.114-0.114*c-0.497*s
            ),
            vec3(
                0.299-0.299*c-0.328*s,
                0.587+0.413*c+0.035*s,
                0.114-0.114*c+0.292*s
            ),
            vec3(
                0.299-0.300*c+1.250*s,
                0.587-0.588*c-1.050*s,
                0.114+0.886*c-0.203*s
            )
        );
    }

    color.r = mix(litColor.r, brightColor.r, pulseR);
    color.g = mix(litColor.g, brightColor.g, pulseG);
    color.b = mix(litColor.b, brightColor.b, pulseB);

    return color;
}

vec4 applyGlow(vec4 color) {
    vec4 glow = vec4(
        color.rgb * glowColor.rgb * glowColor.a,
        color.a
    );

    float sat = glowAdjust.x;

    if (sat != 1.0) {
        vec3 gray = vec3(
            dot(glow.rgb, vec3(0.299, 0.587, 0.114))
        );

        glow.rgb = mix(gray, glow.rgb, sat);
    }

    float h = glowAdjust.y;

    if (h != 0.0) {
        float ha = h * 0.017453292;
        float c = cos(ha);
        float s = sin(ha);

        glow.rgb *= mat3(
            vec3(
                0.299+0.701*c+0.168*s,
                0.587-0.587*c+0.330*s,
                0.114-0.114*c-0.497*s
            ),
            vec3(
                0.299-0.299*c-0.328*s,
                0.587+0.413*c+0.035*s,
                0.114-0.114*c+0.292*s
            ),
            vec3(
                0.299-0.300*c+1.250*s,
                0.587-0.588*c-1.050*s,
                0.114+0.886*c-0.203*s
            )
        );
    }

    float el = glowAdjust.z;

    #ifndef EMISSIVE
    if (el > 0.0) {
        float em =
            1.0 - el * (
                (lightMapColor.r
                    + lightMapColor.g
                    + lightMapColor.b) / 3.0
            );

        glow.rgb *= max(0.0, em);
    }
    #endif

    return glow;
}

void main() {
    vec4 color = texture(Sampler0, texCoord0);

    bool trim = isTrim();

#ifdef ALPHA_CUTOUT
    if (color.a < ALPHA_CUTOUT) {
        discard;
    }
#endif

#ifdef PER_FACE_LIGHTING
    color *= (
        gl_FrontFacing
            ? vertexPerFaceColorFront
            : vertexPerFaceColorBack
    ) * ColorModulator;
#else
    color *= vertexColor * ColorModulator;
#endif

#ifndef NO_OVERLAY
    color.rgb = mix(
        overlayColor.rgb,
        color.rgb,
        overlayColor.a
    );
#endif

#ifndef EMISSIVE
    if (trim) {
        int mode = int(glowAdjust.w + 0.5);

        if (mode == 0) {
            color = applyPulse(color);
        } else if (mode == 1) {
            color = applyGlow(color);
        } else {
            // Vanilla mode.
            color *= lightMapColor;
        }
    } else {
        color *= lightMapColor;
    }
#else
    if (trim) {
        int mode = int(glowAdjust.w + 0.5);

        if (mode == 0) {
            color = applyPulse(color);
        } else if (mode == 1) {
            color = applyGlow(color);
        }
    }
#endif

    fragColor = apply_fog(
        color,
        sphericalVertexDistance,
        cylindricalVertexDistance,
        FogEnvironmentalStart,
        FogEnvironmentalEnd,
        FogRenderDistanceStart,
        FogRenderDistanceEnd,
        FogColor
    );
}
