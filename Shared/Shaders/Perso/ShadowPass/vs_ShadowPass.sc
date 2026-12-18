$input a_position
#include <bgfx_shader.sh>

void main()
{
	vec4 position4 = vec4(a_position, 1.0);
	gl_Position = mul(u_modelViewProj, position4 );
}