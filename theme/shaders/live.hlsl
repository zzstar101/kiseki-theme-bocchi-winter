// ============================================================================
// Kiseki Terminal — Bocchi Winter Live Cozy-Snow Shader (Windows Terminal)
//
// Falling winter snow flurries, gentle starry-window bokeh twinkle, warm
// smartphone glow breathing, and cyan-gold eye sparkle — code text stays
// razor sharp via Porter-Duff Source-Over compositing and Kiseki's full-bleed
// Windows Terminal transparent overlay bridge.
// ============================================================================

Texture2D shaderTexture : register(t0);
Texture2D imageTexture : register(t1);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
    float Time;
    float Scale;
    float2 Resolution;
    float4 Background;
};

float kiseki_hash21(float2 p) {
    p = frac(p * float2(127.1, 311.7));
    p += dot(p, p + 34.5);
    return frac(p.x * p.y);
}

float3 kiseki_sample_wall(float2 sampleUV, float2 imgSize, float texelPerPx) {
    float3 result;
#if KISEKI_QUALITY_LEVEL >= 2
    if (texelPerPx > 1.35) {
        float2 stepUV = texelPerPx / max(imgSize, float2(1.0, 1.0));
        float3 c0 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(-0.125, -0.375) * stepUV)).rgb;
        float3 c1 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(0.375, -0.125) * stepUV)).rgb;
        float3 c2 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(-0.375, 0.125) * stepUV)).rgb;
        float3 c3 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(0.125, 0.375) * stepUV)).rgb;
        result = 0.25 * (c0 + c1 + c2 + c3);
    } else {
        result = imageTexture.Sample(samplerState, saturate(sampleUV)).rgb;
    }
#else
    result = imageTexture.Sample(samplerState, saturate(sampleUV)).rgb;
#endif
    return result;
}

float2 kiseki_snow_layer(float2 dipUV, float gridScale, float speed, float seed, float flakeRadius) {
    float2 p = dipUV * gridScale;
    p.x += Time * speed * 0.16;
    p.y -= Time * speed * 0.52;

    float2 id = floor(p);
    float2 f = frac(p) - 0.5;
    float h = kiseki_hash21(id + seed);
    if (h < 0.58) {
        return float2(0.0, 0.0);
    }

    float h2 = kiseki_hash21(id * 1.73 + seed * 11.3);
    float phase = h * 24.0 + Time * (0.95 + h2 * 1.15);
    float2 sway = float2(sin(phase * 0.85) * 0.22, cos(phase * 0.65) * 0.10);
    float2 q = f - sway;

    float r = flakeRadius * (0.62 + 0.72 * h2);
    float dist = length(q);
    float core = 1.0 - smoothstep(0.0, max(r, 0.008), dist);
    float halo = (1.0 - smoothstep(0.0, max(r * 2.5, 0.018), dist)) * 0.34;
    float twinkle = 0.65 + 0.35 * sin(phase * 1.45);

    return float2((core + halo) * twinkle, h2);
}

float4 main(float4 pos : SV_POSITION, float2 tex : TEXCOORD) : SV_TARGET {
    float texW, texH;
    shaderTexture.GetDimensions(texW, texH);
    float2 texSize = max(float2(texW, texH), float2(1.0, 1.0));
    float2 uv = saturate(pos.xy / texSize);
    float4 term = shaderTexture.Load(int3(pos.xy, 0));

    float imgW, imgH;
    imageTexture.GetDimensions(imgW, imgH);
    float2 imgSize = max(float2(imgW, imgH), float2(1.0, 1.0));
    float coverage, texelPerPx;
    float2 imgUV = kiseki_wallpaper_uv(uv, texSize, imgSize, coverage, texelPerPx);

    float narrow = kiseki_narrow_factor(texSize);
    float bgOpacity = KISEKI_BG_OPACITY * lerp(0.28, 1.0, narrow) * coverage;

    float3 wall = kiseki_sample_wall(imgUV, imgSize, texelPerPx);
    float3 animBg = lerp(KISEKI_BASE_BG, wall, bgOpacity);

    float zoneFade = lerp(
        0.22,
        1.0,
        smoothstep(KISEKI_SAFE_ZONE_END_X - 0.12, KISEKI_SAFE_ZONE_END_X + 0.16, uv.x)
    );

    float dipUnit = max(kiseki_dip_unit(texSize, Scale), 1.0);
    float2 dipUV = pos.xy / dipUnit;
    float2 dipSize = texSize / dipUnit;

    float speed = KISEKI_PARAM_SNOW_SPEED;
    float sOp = KISEKI_PARAM_SNOW_OPACITY;
    float3 warmGold = float3(1.0, 0.831, 0.400);
    float3 snowWhite = float3(1.0, 0.961, 0.980);
    float3 winterLilac = float3(0.820, 0.620, 1.0);

    // --- 1. Cozy smartphone warm screen glow & cyan-gold eye sparkle --------
    float phoneDist = length((imgUV - float2(0.653, 0.659)) * float2(1.45, 1.0));
    float phoneHalo = exp(-phoneDist * 6.8) * narrow * coverage;
    float phoneBreath = 0.55 + 0.45 * sin(Time * KISEKI_PARAM_PHONE_GLOW_HZ + 0.4);
    float3 phoneCol = lerp(KISEKI_ACCENT_PRIMARY, float3(1.0, 0.92, 0.96), 0.52);
    animBg += phoneCol * phoneHalo * (0.075 * phoneBreath);

    float leftEyeD = length((imgUV - float2(0.702, 0.585)) * float2(1.65, 1.0));
    float rightEyeD = length((imgUV - float2(0.783, 0.585)) * float2(1.65, 1.0));
    float eyeHalo = (exp(-leftEyeD * 18.0) + exp(-rightEyeD * 18.0)) * narrow * coverage;
    float eyePulse = 0.55 + 0.45 * sin(Time * (KISEKI_PARAM_BOKEH_TWINKLE_HZ * 1.15) + 1.1);
    float3 eyeCol = lerp(KISEKI_ACCENT_SECONDARY, warmGold, 0.25);
    animBg += eyeCol * eyeHalo * (0.042 * eyePulse);

    // --- 2. Far gentle winter snowfall (Eco / Balanced / Ultra) -------------
    float2 farSnow = kiseki_snow_layer(dipUV, 6.6, 0.34 * speed, 4.3, 0.042);
    float3 farCol = lerp(snowWhite, KISEKI_ACCENT_SECONDARY, farSnow.y * 0.38);
    animBg += farCol * farSnow.x * (sOp * 0.72) * zoneFade;

#if KISEKI_QUALITY_LEVEL >= 2
    // --- 3. Starry winter window bokeh twinkle behind Bocchi's hood ---------
    float winMask = smoothstep(0.46, 0.56, imgUV.x)
        * (1.0 - smoothstep(0.78, 0.86, imgUV.x))
        * smoothstep(0.16, 0.24, imgUV.y)
        * (1.0 - smoothstep(0.47, 0.54, imgUV.y))
        * narrow * coverage;
    float luma = dot(animBg, float3(0.299, 0.587, 0.114));
    float winSpark = smoothstep(0.28, 0.72, luma) * winMask;
    float winWave = 0.5 + 0.5 * sin(Time * KISEKI_PARAM_BOKEH_TWINKLE_HZ + imgUV.x * 18.0 + imgUV.y * 14.0);
    animBg += lerp(KISEKI_ACCENT_SECONDARY, winterLilac, 0.45) * winSpark * (0.14 * winWave);

    // --- 4. Near soft-focus winter snow flurries ----------------------------
    float2 nearSnow = kiseki_snow_layer(dipUV, 3.9, 0.52 * speed, 15.7, 0.062);
    float3 nearCol = lerp(snowWhite, KISEKI_ACCENT_PRIMARY, nearSnow.y * 0.26);
    animBg += nearCol * nearSnow.x * (sOp * 0.92) * zoneFade * narrow;

    // --- 5. Drifting rose, cyan & golden winter bokeh orbs ------------------
    [unroll]
    for (int i = 0; i < 5; i++) {
        float fi = (float)i;
        float2 center = float2(
            0.42 + 0.52 * frac(sin(fi * 19.13 + 1.7) * 43758.5453),
            0.14 + 0.72 * frac(sin(fi * 71.37 + 3.2) * 43758.5453)
        );
        float2 drift = float2(
            sin(Time * (0.24 + fi * 0.05) + fi * 2.3) * 0.050,
            cos(Time * (0.20 + fi * 0.04) + fi * 1.9) * 0.042
        );
        float2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(Time * (KISEKI_PARAM_BOKEH_TWINKLE_HZ * (0.72 + fi * 0.14)) + fi * 3.1), 2.0);
        float orb = exp(-d * 104.0) * 0.42 + exp(-d * 24.0) * 0.12;
        float3 orbCol = (i == 0 || i == 3)
            ? KISEKI_ACCENT_SECONDARY
            : ((i == 1 || i == 4) ? KISEKI_ACCENT_PRIMARY : warmGold);
        animBg += orbCol * orb * orbPulse * zoneFade * narrow;
    }
#else
    [unroll]
    for (int i = 0; i < 2; i++) {
        float fi = (float)i;
        float2 center = float2(
            0.54 + 0.36 * frac(sin(fi * 19.13 + 1.7) * 43758.5453),
            0.20 + 0.58 * frac(sin(fi * 71.37 + 3.2) * 43758.5453)
        );
        float2 drift = float2(
            sin(Time * (0.24 + fi * 0.05) + fi * 2.3) * 0.042,
            cos(Time * (0.20 + fi * 0.04) + fi * 1.9) * 0.036
        );
        float2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(Time * (KISEKI_PARAM_BOKEH_TWINKLE_HZ * (0.72 + fi * 0.14)) + fi * 3.1), 2.0);
        float orb = exp(-d * 104.0) * 0.38 + exp(-d * 24.0) * 0.10;
        float3 orbCol = (i == 0) ? KISEKI_ACCENT_SECONDARY : KISEKI_ACCENT_PRIMARY;
        animBg += orbCol * orb * orbPulse * zoneFade * narrow;
    }
#endif

#if KISEKI_QUALITY_LEVEL >= 3
    // --- 6. Ultra delicate sparkling frost diamond-dust ---------------------
    float2 frost = kiseki_snow_layer(dipUV, 10.4, 0.22 * speed, 31.4, 0.026);
    float3 frostCol = lerp(winterLilac, warmGold, frost.y);
    animBg += frostCol * frost.x * (sOp * 0.62) * zoneFade * narrow;
#endif

    // --- 7. Exact Porter-Duff Source-Over compositing -----------------------
    float4 bgPremul = float4(saturate(animBg) * KISEKI_WINDOW_ALPHA, KISEKI_WINDOW_ALPHA);
    float4 outColor;
    outColor.rgb = term.rgb + bgPremul.rgb * (1.0 - term.a);
    outColor.a = term.a + bgPremul.a * (1.0 - term.a);
    return saturate(outColor);
}
