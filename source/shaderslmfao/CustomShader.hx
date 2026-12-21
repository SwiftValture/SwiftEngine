package shaderslmfao;

import flixel.system.FlxAssets.FlxShader;
import openfl.display.BitmapData;
import openfl.utils.Assets;

using StringTools;

class CustomShader extends FlxShader
{
	public var shaderName(default, null):String;
	public var time:Float = 0;

	public function new(fragName:String, ?vertName:String)
	{
		super();

		shaderName = fragName;

		var frag:Null<String> = loadSource(fragName, 'frag');
		if (frag == null)
		{
			trace('Shader: ' + fragName + ' wurde nicht gefunden (shaders/' + fragName + '.frag)');
		}
		else
		{
			glFragmentSource = prepare(frag);
		}

		if (vertName != null)
		{
			var vert:Null<String> = loadSource(vertName, 'vert');
			if (vert != null)
				glVertexSource = vert;
			else
				trace('Shader: ' + vertName + ' wurde nicht gefunden (shaders/' + vertName + '.vert)');
		}

		@:privateAccess __initGL();
	}

	static function loadSource(name:String, ext:String):Null<String>
	{
		var n:String = name;
		if (n.toLowerCase().endsWith('.' + ext))
			n = n.substr(0, n.length - ext.length - 1);

		var id:String = ext == 'frag' ? Paths.frag(n) : Paths.vert(n);
		if (!Assets.exists(id))
			return null;

		return Assets.getText(id);
	}

	static final FRAGMENT_HEADER:String = '
varying float openfl_Alphav;
varying vec4 openfl_ColorMultiplierv;
varying vec4 openfl_ColorOffsetv;
varying vec2 openfl_TextureCoordv;

uniform bool openfl_HasColorTransform;
uniform vec2 openfl_TextureSize;
uniform sampler2D bitmap;

uniform bool hasTransform;
uniform bool hasColorTransform;

vec4 flixel_texture2D(sampler2D bitmap, vec2 coord)
{
	vec4 color = texture2D(bitmap, coord);
	if (!(hasTransform || openfl_HasColorTransform))
		return color;

	if (color.a == 0.0)
		return vec4(0.0, 0.0, 0.0, 0.0);

	if (openfl_HasColorTransform || hasColorTransform)
	{
		color = vec4(color.rgb / color.a, color.a);
		vec4 mult = vec4(openfl_ColorMultiplierv.rgb, 1.0);
		color = clamp(openfl_ColorOffsetv + (color * mult), 0.0, 1.0);

		if (color.a == 0.0)
			return vec4(0.0, 0.0, 0.0, 0.0);

		return vec4(color.rgb * color.a * openfl_Alphav, color.a * openfl_Alphav);
	}

	return color * openfl_Alphav;
}
';

	static function prepare(src:String):String
	{
		src = src.replace('#pragma header', FRAGMENT_HEADER);
		src = src.replace('#pragma body', '');
		return src;
	}

	public function hasUniform(name:String):Bool
	{
		return data != null && Reflect.field(data, name) != null;
	}

	public function hset(name:String, value:Dynamic):Dynamic
	{
		var p:Dynamic = data == null ? null : Reflect.field(data, name);
		if (p == null)
		{
			trace('Shader ' + shaderName + ': Uniform "' + name + '" existiert nicht');
			return value;
		}

		if ((value is BitmapData))
			p.input = value;
		else if ((value is Array))
			p.value = value;
		else
			p.value = [value];

		return value;
	}

	public function hget(name:String):Dynamic
	{
		var p:Dynamic = data == null ? null : Reflect.field(data, name);
		if (p == null)
			return null;

		var v:Array<Dynamic> = p.value;
		if (v == null)
			return p.input;

		return v.length == 1 ? v[0] : v;
	}

	public function update(elapsed:Float):Void
	{
		time += elapsed;

		for (n in ['iTime', 'uTime', 'time'])
		{
			if (hasUniform(n))
				hset(n, time);
		}
	}
}
