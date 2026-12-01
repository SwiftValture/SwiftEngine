#pragma header

uniform float uniform_;

void main()
{
	vec4 c = flixel_texture2D(bitmap, openfl_TextureCoordv);
	// kleiner shader test nur fuer farbe
	gl_FragColor = vec4(c.rgb * (uniform_ * 0.5), c.a);
}
