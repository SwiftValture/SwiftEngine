package graphics;

import flixel.FlxCamera;
import flixel.system.FlxAssets.FlxShader;
import openfl.filters.BitmapFilter;
import openfl.filters.ShaderFilter;

class ShaderCamera extends FlxCamera
{
	public var shader(default, set):FlxShader;

	var __shaders:Array<FlxShader> = [];
	var __shaderFilters:Array<ShaderFilter> = [];

	function set_shader(value:FlxShader):FlxShader
	{
		if (shader == value)
			return value;

		if (shader != null)
			removeShader(shader);

		shader = value;

		if (value != null)
			addShader(value);

		return value;
	}

	public function addShader(s:FlxShader):FlxShader
	{
		if (s == null || __shaders.indexOf(s) != -1)
			return s;

		var f = new ShaderFilter(s);
		__shaders.push(s);
		__shaderFilters.push(f);

		var out:Array<BitmapFilter> = filters == null ? [] : filters.copy();
		out.push(f);
		filters = out;

		return s;
	}

	public function removeShader(s:FlxShader):Void
	{
		var i = __shaders.indexOf(s);
		if (i == -1)
			return;

		var f = __shaderFilters[i];
		__shaders.splice(i, 1);
		__shaderFilters.splice(i, 1);

		if (filters != null)
		{
			var out:Array<BitmapFilter> = filters.copy();
			out.remove(f);
			filters = out;
		}

		if (shader == s)
			shader = null;
	}

	public function clearShaders():Void
	{
		while (__shaders.length > 0)
			removeShader(__shaders[0]);
	}
}
