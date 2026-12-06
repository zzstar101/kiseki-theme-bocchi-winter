// ============================================================================
// Kiseki Terminal — Bocchi Winter Live Cozy-Snow Shader (Ghostty postprocess)
//
// Falling winter snow flurries, gentle starry-window bokeh twinkle, warm
// smartphone glow breathing, and cyan-gold eye sparkle locked to the artwork
// across any viewport aspect ratio — text stays razor sharp via
// `kiseki_bg_mask`, `kiseki_dip_unit`, and `kiseki_narrow_factor`.
// ============================================================================

float kiseki_hash21(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 34.5);
    return fract(p.x * p.y);
}

vec3 kiseki_unpremul(vec4 texel) {
    return texel.rgb / max(texel.a, 0.001);
}

// Soft drifting winter snowflakes falling gently downward
// (canonical top-left origin: uv.y = 0 at top -> subtracting Time moves flakes down)
vec2 kiseki_snow_layer(vec2 dipUV, float gridScale, float speed, float seed, float flakeRadius) {
    vec2 p = dipUV * gridScale;
    p.x += iTime * speed * 0.16;
    p.y -= iTime * speed * 0.52;

    vec2 id = floor(p);
    vec2 f = fract(p) - 0.5;
    float h = kiseki_hash21(id + seed);
    if (h < 0.58) {
        return vec2(0.0);
    }

    float h2 = kiseki_hash21(id * 1.73 + seed * 11.3);
    float phase = h * 24.0 + iTime * (0.95 + h2 * 1.15);
    vec2 sway = vec2(sin(phase * 0.85) * 0.22, cos(phase * 0.65) * 0.10);
    vec2 q = f - sway;

    float r = flakeRadius * (0.62 + 0.72 * h2);
    float dist = length(q);
    float core = 1.0 - smoothstep(0.0, max(r, 0.008), dist);
    float halo = (1.0 - smoothstep(0.0, max(r * 2.5, 0.018), dist)) * 0.34;
    float twinkle = 0.65 + 0.35 * sin(phase * 1.45);

    return vec2((core + halo) * twinkle, h2);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 res = max(iResolution.xy, vec2(1.0));
    vec2 uv = fragCoord / res;
    vec4 term = texture(iChannel0, uv);
    vec3 col = kiseki_unpremul(term);

    float bgMask = kiseki_bg_mask(term, uv);
    float narrow = kiseki_narrow_factor(res);

    // Reconstruct bottom-right cover UV for our 16:9 artwork so landmark glows
    // stay aligned across 16:9, 16:10 MacBook, 21:9 ultrawide, and split panes.
    float viewAspect = res.x / max(res.y, 1.0);
    vec2 wallSpan = vec2(
        min(viewAspect * 0.5625, 1.0),
        min(1.777778 / max(viewAspect, 0.001), 1.0)
    );
    vec2 artUV = clamp(uv * wallSpan + (vec2(1.0) - wallSpan), 0.0, 1.0);

    // Keep left codeSafeZone whisper-quiet while right winter scene shimmers
    float zoneFade = mix(
        0.22,
        1.0,
        smoothstep(KISEKI_SAFE_ZONE_END_X - 0.12, KISEKI_SAFE_ZONE_END_X + 0.16, uv.x)
    );

    float dipUnit = max(kiseki_dip_unit(res), 1.0);
    vec2 dipUV = fragCoord / dipUnit;
    vec2 dipSize = res / dipUnit;

    float speed = KISEKI_PARAM_SNOW_SPEED;
    float sOp = KISEKI_PARAM_SNOW_OPACITY;
    vec3 warmGold = vec3(1.0, 0.831, 0.400);
    vec3 snowWhite = vec3(1.0, 0.961, 0.980);
    vec3 winterLilac = vec3(0.820, 0.620, 1.0);

    // --- 1. Cozy smartphone warm screen glow & cyan-gold eye sparkle --------
    float phoneDist = length((artUV - vec2(0.653, 0.659)) * vec2(1.45, 1.0));
    float phoneHalo = exp(-phoneDist * 6.8) * narrow;
    float phoneBreath = 0.55 + 0.45 * sin(iTime * KISEKI_PARAM_PHONE_GLOW_HZ + 0.4);
    vec3 phoneCol = mix(KISEKI_ACCENT_PRIMARY, vec3(1.0, 0.92, 0.96), 0.52);
    col += phoneCol * phoneHalo * (0.075 * phoneBreath) * bgMask;

    float leftEyeD = length((artUV - vec2(0.702, 0.585)) * vec2(1.65, 1.0));
    float rightEyeD = length((artUV - vec2(0.783, 0.585)) * vec2(1.65, 1.0));
    float eyeHalo = (exp(-leftEyeD * 18.0) + exp(-rightEyeD * 18.0)) * narrow;
    float eyePulse = 0.55 + 0.45 * sin(iTime * (KISEKI_PARAM_BOKEH_TWINKLE_HZ * 1.15) + 1.1);
    vec3 eyeCol = mix(KISEKI_ACCENT_SECONDARY, warmGold, 0.25);
    col += eyeCol * eyeHalo * (0.042 * eyePulse) * bgMask;

    // --- 2. Far gentle winter snowfall (Eco / Balanced / Ultra) -------------
    vec2 farSnow = kiseki_snow_layer(dipUV, 6.6, 0.34 * speed, 4.3, 0.042);
    vec3 farCol = mix(snowWhite, KISEKI_ACCENT_SECONDARY, farSnow.y * 0.38);
    col += farCol * farSnow.x * (sOp * 0.72) * zoneFade * bgMask;

#if KISEKI_QUALITY_LEVEL >= 2
    // --- 3. Starry winter window bokeh twinkle behind Bocchi's hood ---------
    float winMask = smoothstep(0.46, 0.56, artUV.x)
        * (1.0 - smoothstep(0.78, 0.86, artUV.x))
        * smoothstep(0.16, 0.24, artUV.y)
        * (1.0 - smoothstep(0.47, 0.54, artUV.y))
        * narrow;
    float luma = dot(col, vec3(0.299, 0.587, 0.114));
    float winSpark = smoothstep(0.28, 0.72, luma) * winMask * bgMask;
    float winWave = 0.5 + 0.5 * sin(iTime * KISEKI_PARAM_BOKEH_TWINKLE_HZ + artUV.x * 18.0 + artUV.y * 14.0);
    col += mix(KISEKI_ACCENT_SECONDARY, winterLilac, 0.45) * winSpark * (0.14 * winWave);

    // --- 4. Near soft-focus winter snow flurries ----------------------------
    vec2 nearSnow = kiseki_snow_layer(dipUV, 3.9, 0.52 * speed, 15.7, 0.062);
    vec3 nearCol = mix(snowWhite, KISEKI_ACCENT_PRIMARY, nearSnow.y * 0.26);
    col += nearCol * nearSnow.x * (sOp * 0.92) * zoneFade * bgMask * narrow;

    // --- 5. Drifting rose, cyan & golden winter bokeh orbs ------------------
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        vec2 center = vec2(
            0.42 + 0.52 * fract(sin(fi * 19.13 + 1.7) * 43758.5453),
            0.14 + 0.72 * fract(sin(fi * 71.37 + 3.2) * 43758.5453)
        );
        vec2 drift = vec2(
            sin(iTime * (0.24 + fi * 0.05) + fi * 2.3) * 0.050,
            cos(iTime * (0.20 + fi * 0.04) + fi * 1.9) * 0.042
        );
        vec2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(iTime * (KISEKI_PARAM_BOKEH_TWINKLE_HZ * (0.72 + fi * 0.14)) + fi * 3.1), 2.0);
        float orb = exp(-d * 104.0) * 0.42 + exp(-d * 24.0) * 0.12;
        vec3 orbCol = (i == 0 || i == 3)
            ? KISEKI_ACCENT_SECONDARY
            : ((i == 1 || i == 4) ? KISEKI_ACCENT_PRIMARY : warmGold);
        col += orbCol * orb * orbPulse * zoneFade * bgMask * narrow;
    }
#else
    for (int i = 0; i < 2; i++) {
        float fi = float(i);
        vec2 center = vec2(
            0.54 + 0.36 * fract(sin(fi * 19.13 + 1.7) * 43758.5453),
            0.20 + 0.58 * fract(sin(fi * 71.37 + 3.2) * 43758.5453)
        );
        vec2 drift = vec2(
            sin(iTime * (0.24 + fi * 0.05) + fi * 2.3) * 0.042,
            cos(iTime * (0.20 + fi * 0.04) + fi * 1.9) * 0.036
        );
        vec2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(iTime * (KISEKI_PARAM_BOKEH_TWINKLE_HZ * (0.72 + fi * 0.14)) + fi * 3.1), 2.0);
        float orb = exp(-d * 104.0) * 0.38 + exp(-d * 24.0) * 0.10;
        vec3 orbCol = (i == 0) ? KISEKI_ACCENT_SECONDARY : KISEKI_ACCENT_PRIMARY;
        col += orbCol * orb * orbPulse * zoneFade * bgMask * narrow;
    }
#endif

#if KISEKI_QUALITY_LEVEL >= 3
    // --- 6. Ultra delicate sparkling frost diamond-dust ---------------------
    vec2 frost = kiseki_snow_layer(dipUV, 10.4, 0.22 * speed, 31.4, 0.026);
    vec3 frostCol = mix(winterLilac, warmGold, frost.y);
    col += frostCol * frost.x * (sOp * 0.62) * zoneFade * bgMask * narrow;
#endif

    vec3 outRgb = clamp(col, 0.0, 1.0);
    fragColor = vec4(outRgb * term.a, term.a);
}
