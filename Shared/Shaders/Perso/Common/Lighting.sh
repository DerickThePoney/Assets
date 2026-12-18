
#ifndef __LIGHTING__
#define __LIGHTING__
#include <bgfx_shader.sh>

// Sun light info:
// [0] sun position
// [1] light color
// [2] ambient color
// [3] intensity, active, and casts-shadows
uniform vec4 u_SunLight[4];

// Sun shadow map
SAMPLER2D(s_SunShadowMap,  4);

// Sun view proj, [0] is view, [1] is proj
uniform mat4 u_SunViewProj[2];

float computeDiffuseLightingIntensity(vec3 normalDirection, vec3 lightDirection)
{
    return max(0, dot(normalDirection, lightDirection));
}

float computeAmbiantLighting()
{
    return 0.2;
}

vec4 computeNoSunLightedColor(vec3 normalDirection, vec4 unlightedColor)
{
    // TODO REWORK THIS PATH
    vec3 lightDirection = normalize(vec3(1, 1, 0));

    float ambiantLight = computeAmbiantLighting();

    float diffuseLighting = computeDiffuseLightingIntensity(normalDirection, lightDirection);

    float lightingIntensity = (ambiantLight + diffuseLighting) / (1.0 + ambiantLight);
    return vec4(lightingIntensity * unlightedColor.rgb, unlightedColor.a);
}

float computeSunShadow(vec3 worldPosition)
{
    if (u_SunLight[3].z < 0.5)
        return 1.0;

    vec4 lightView = mul(u_SunViewProj[0], vec4(worldPosition, 1.0));
    vec4 lightClip = mul(u_SunViewProj[1], lightView);
    vec3 ndc = lightClip.xyz / lightClip.w;

    vec2 uv;
    uv.x = ndc.x * 0.5 + 0.5;
    uv.y = ndc.y * -0.5 + 0.5;

    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0 || ndc.z < 0.0 || ndc.z > 1.0)
        return 1.0;

    float receiver = ndc.z - 0.002;

    vec2 size = textureSize(s_SunShadowMap, 0);
    float texel = 1.0 / size.x;
    float visibility = 0.0;
    for (int y = -2; y <= 2; ++y)
    {
        for (int x = -2; x <= 2; ++x)
        {
            vec2 sampleUv = uv + vec2(float(x), float(y)) * texel;
            if (sampleUv.x < 0.0 || sampleUv.x > 1.0 || sampleUv.y < 0.0 || sampleUv.y > 1.0)
            {
                visibility += 1.0;
            }
            else
            {
                float mapDepth = texture2D(s_SunShadowMap, sampleUv).x;
                visibility += (receiver > mapDepth) ? 0.0 : 1.0;
            }
        }
    }

    return visibility / 25.0;
}

vec4 computeLightedColor(vec3 normalDirection, vec4 unlightedColor, vec3 worldPosition)
{
    vec4 resultingColor = vec4(0.0, 0.0, 0.0, 0.0);
    if (u_SunLight[3].y == 1.0)
    {
        vec3 objectPosition = mul(u_model[0], vec4(0.0, 0.0, 0.0, 1.0)).xyz;
        vec3 lightDirection = normalize(u_SunLight[0].xyz - objectPosition);

        vec3 lightColor = u_SunLight[1].xyz;
        vec3 ambientColor = u_SunLight[2].xyz;
        float intensity = u_SunLight[3].x;
        float ndotl = saturate(dot(normalize(normalDirection), lightDirection));
        float shadow = computeSunShadow(worldPosition);
        vec3 lighting = ambientColor + lightColor * intensity * ndotl * shadow;
        resultingColor = vec4(unlightedColor.rgb * lighting, unlightedColor.a);
    }
    else
    {
        resultingColor = computeNoSunLightedColor(normalDirection, unlightedColor);
    }

    return resultingColor;
}

#endif // __LIGHTING__