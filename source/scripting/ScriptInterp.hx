package scripting;

import hscript.Interp;
import shaderslmfao.CustomShader;

using StringTools;

class ScriptInterp extends Interp
{
	public static var SEARCH_PACKAGES:Array<String> = [
		"ui.",
		"shaderslmfao.",
		"backend.",
		"input.",
		"song.",
		"gameplay.",
		"characters.",
		"stages.",
		"cutscenes.",
		"scripting.",
		"states.",
		"substates.",
		"editors.",
		"menu.",
		"graphics.",
		"flixel.",
		"flixel.math.",
		"flixel.util.",
		"flixel.tweens.",
		"flixel.text.",
		"flixel.group.",
		"flixel.sound.",
		"flixel.system.",
		"flixel.graphics.",
		"flixel.graphics.frames.",
		"flixel.addons.display.",
		"flixel.addons.effects.",
		"flixel.addons.transition.",
		"flixel.addons.text.",
		"flixel.addons.util.",
		"animate.",
		"openfl.display.",
		"openfl.filters.",
		"openfl.geom.",
		"openfl.utils.",
		"openfl.media.",
		"lime.utils.",
		"haxe.",
		"haxe.io.",
	];

	static var typeCache:Map<String, Dynamic> = new Map();
	static var missCache:Map<String, Bool> = new Map();

	override public function resolve(id:String, doException:Bool = true, allowProperty:Bool = true):Dynamic
	{
		var v:Dynamic = super.resolve(id, false, allowProperty);
		if (v != null)
			return v;

		var t:Dynamic = findShortType(id);
		if (t != null)
			return t;

		return doException ? super.resolve(id, true, allowProperty) : null;
	}

	static function findShortType(id:String):Dynamic
	{
		if (id == null || id.length == 0 || id.indexOf(".") != -1)
			return null;
		if (typeCache.exists(id))
			return typeCache.get(id);
		if (missCache.exists(id))
			return null;

		if (id.charAt(0) != id.charAt(0).toUpperCase())
		{
			missCache.set(id, true);
			return null;
		}

		for (p in SEARCH_PACKAGES)
		{
			var full:String = p + id;

			var cls:Class<Dynamic> = Type.resolveClass(full);
			if (cls == null)
				cls = Type.resolveClass(p + "_" + id + "." + id + "_Impl_");
			if (cls != null)
			{
				typeCache.set(id, cls);
				return cls;
			}

			var en:Enum<Dynamic> = Type.resolveEnum(full);
			if (en != null)
			{
				typeCache.set(id, en);
				return en;
			}
		}

		missCache.set(id, true);
		return null;
	}

	override function get(o:Dynamic, f:String):Dynamic
	{
		if ((o is CustomShader))
		{
			var s:CustomShader = cast o;
			if (s.hasUniform(f))
				return s.hget(f);
		}

		return super.get(o, f);
	}

	override function set(o:Dynamic, f:String, v:Dynamic):Dynamic
	{
		if ((o is CustomShader))
		{
			var s:CustomShader = cast o;
			if (s.hasUniform(f))
				return s.hset(f, v);
		}

		return super.set(o, f, v);
	}
}
