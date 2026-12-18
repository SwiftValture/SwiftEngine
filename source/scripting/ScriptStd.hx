package scripting;

@:keep
class ScriptStd
{
	public static function int(x:Float):Int
		return Std.int(x);

	public static function string(s:Dynamic):String
		return Std.string(s);

	public static function parseInt(x:String):Null<Int>
		return Std.parseInt(x);

	public static function parseFloat(x:String):Float
		return Std.parseFloat(x);

	public static function random(x:Int):Int
		return Std.random(x);
}
