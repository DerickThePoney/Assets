
#ifndef __LIGHTING__
#define __LIGHTING__
#include <bgfx_shader.sh>

// Sun light info:
// [0] sun position
// [1] light color
// [2] ambient color
// [3] intensity, active, and casts-shadows
uniform vec4 u_SunLight[4];

float computeDiffuseLightingIntensity(vec3 normalDirection, vec3 lightDirection)
{
    return max(0, dot(normalDirection, lightDirection));
}

float computeAmbiantLighting()
{
    return 0.2;
}

vec4 computeLightedColor(vec3 normalDirection, vec4 unlightedColor)
{
    vec4 resultingColor = vec4(0.0,0.0,0.0,0.0);
    if (u_SunLight[3].y == 1.0)
    {
        vec3 objectPosition = mul(u_model[0], vec4(0.0, 0.0, 0.0, 1.0)).xyz;
        vec3 lightDirection = normalize(u_SunLight[0].xyz - objectPosition);

        vec3 lightColor = u_SunLight[1].xyz;
        vec3 ambientColor = u_SunLight[2].xyz;
        float intensity = u_SunLight[3].x;
        float ndotl = saturate(dot(normalize(normalDirection), lightDirection));
        vec3 lighting = ambientColor + lightColor * intensity * ndotl;
        resultingColor = vec4(unlightedColor.rgb * lighting, unlightedColor.a);
    }
    else
    {
        // TODO REWORK THIS PATH
        vec3 lightDirection = normalize(vec3(1, 1, 0));

        float ambiantLight = computeAmbiantLighting();

        float diffuseLighting = computeDiffuseLightingIntensity(normalDirection, lightDirection);

        float lightingIntensity = (ambiantLight + diffuseLighting) / (1.0 + ambiantLight);
        resultingColor = vec4(lightingIntensity * unlightedColor.rgb, unlightedColor.a);
    }    

    return resultingColor;
}

#endif // __LIGHTING__