package shaderslmfao;

import flixel.system.FlxAssets.FlxShader;

@:dox(hide)
class PixelPerfectShader extends FlxShader
{
	@:glFragmentSource('
	#pragma header

	uniform float uPixelSize;
	uniform vec2 uTexSize;

	void main()
	{
		vec2 size = (uTexSize.x > 0.0 && uTexSize.y > 0.0) ? uTexSize : openfl_TextureSize;
		float px = max(uPixelSize, 1.0);

		vec2 cell = floor(openfl_TextureCoordv * size / px);
		vec2 uv = (cell + 0.5) * px / size;

		// flixel_texture2D beachtet Alpha, Color-Tint und ColorTransform des Sprites
		gl_FragColor = flixel_texture2D(bitmap, uv);
	}')
	public function new()
	{
		super();
		uPixelSize.value = [1.0];
		uTexSize.value = [0.0, 0.0];
	}
}
