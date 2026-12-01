package;

import hscript.Interp;

class ScriptInterp extends Interp
{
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
