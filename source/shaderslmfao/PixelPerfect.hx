package shaderslmfao;

import flixel.FlxCamera;
import flixel.FlxSprite;
import graphics.ShaderCamera;

class PixelPerfect
{
	static var cache:Map<String, PixelPerfectShader> = new Map();

	public static function sprite(spr:FlxSprite, pixelSize:Float = 1):PixelPerfectShader
	{
		var w:Float = spr.graphic != null ? spr.graphic.width : 0;
		var h:Float = spr.graphic != null ? spr.graphic.height : 0;
		var key:String = pixelSize + '_' + w + 'x' + h;

		var s:PixelPerfectShader = cache.get(key);
		if (s == null)
		{
			s = new PixelPerfectShader();
			s.uPixelSize.value = [pixelSize];
			s.uTexSize.value = [w, h];
			cache.set(key, s);
		}

		spr.shader = s;
		return s;
	}

	public static function camera(cam:FlxCamera, pixelSize:Float = 1):PixelPerfectShader
	{
		var s = new PixelPerfectShader();
		s.uPixelSize.value = [pixelSize];
		s.uTexSize.value = [cam.width, cam.height];

		var sc:ShaderCamera = cast cam;
		sc.addShader(s);
		return s;
	}

	public static function removeSprite(spr:FlxSprite):Void
	{
		spr.shader = null;
	}

	public static function removeCamera(cam:FlxCamera, s:PixelPerfectShader):Void
	{
		var sc:ShaderCamera = cast cam;
		sc.removeShader(s);
	}
}
