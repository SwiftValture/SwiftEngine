package scripting;

import hscript.Interp;
import hscript.Parser;
import openfl.utils.Assets;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

using StringTools;

class ScriptHandler
{
	var scripts:Array<{name:String, interp:Interp}> = [];
	var variables:Map<String, Dynamic> = new Map();

	public var fallbackObject:Dynamic = null;

	public var count(get, never):Int;

	function get_count():Int
		return scripts.length;

	public function new() {}

	public function set(name:String, value:Dynamic):Void
	{
		variables.set(name, value);

		for (s in scripts)
			s.interp.variables.set(name, value);
	}

	public function load(folder:String):Void
	{
		#if sys
		if (!FileSystem.exists(folder) || !FileSystem.isDirectory(folder))
		{
			trace('Kein Script wurde gefunden: ' + folder);
			return;
		}

		var files = FileSystem.readDirectory(folder);
		files.sort(function(a, b) return a < b ? -1 : (a > b ? 1 : 0));

		for (file in files)
		{
			if (!file.toLowerCase().endsWith('.hx'))
				continue;

			loadFile(folder + '/' + file, file);
		}
		#else
		var prefix:String = folder.endsWith('/') ? folder : folder + '/';
		var ids:Array<String> = [];

		for (id in Assets.list())
		{
			if (id.startsWith(prefix) && id.toLowerCase().endsWith('.hx') && id.indexOf('/', prefix.length) == -1)
				ids.push(id);
		}

		ids.sort(function(a, b) return a < b ? -1 : (a > b ? 1 : 0));

		for (id in ids)
			loadFile(id, id.substr(prefix.length));
		#end
	}

	public function loadFile(path:String, name:String):Bool
	{
		try
		{
			var interp = new ScriptInterp();
			if (fallbackObject != null)
				interp.scriptObject = fallbackObject;

			for (key in variables.keys())
				interp.variables.set(key, variables.get(key));

			var parser = new Parser();
			parser.allowTypes = true;
			parser.allowJSON = true;
			parser.allowMetadata = true;
			#if sys
			var code:String = File.getContent(path);
			#else
			var code:String = Assets.exists(path) ? Assets.getText(path) : null;
			if (code == null)
				return false;
			#end

			var program = parser.parseString(code);

			interp.execute(program);

			scripts.push({name: name, interp: interp});

			trace('script wurde ausgefuehrt: ' + name);
			return true;
		}
		catch (e:Dynamic)
		{
			trace('HScript error in ' + name + ': ' + e);
		}

		return false;
	}

	public function call(name:String, ?args:Array<Dynamic>):Dynamic
	{
		if (args == null)
			args = [];

		var result:Dynamic = null;

		for (s in scripts)
		{
			var func:Dynamic = s.interp.variables.get(name);

			if (func == null || !Reflect.isFunction(func))
				continue;

			try
			{
				result = Reflect.callMethod(null, func, args);
			}
			catch (e:Dynamic)
			{
				trace('HScript error in ' + s.name + ' (' + name + '): ' + e);
			}
		}

		return result;
	}

	public function callHandled(name:String, ?args:Array<Dynamic>):Bool
	{
		if (args == null)
			args = [];

		var handled:Bool = false;

		for (s in scripts)
		{
			var func:Dynamic = s.interp.variables.get(name);

			if (func == null || !Reflect.isFunction(func))
				continue;

			try
			{
				if (Reflect.callMethod(null, func, args) == true)
					handled = true;
			}
			catch (e:Dynamic)
			{
				trace('HScript error in ' + s.name + ' (' + name + '): ' + e);
			}
		}

		return handled;
	}

	public function destroy():Void
	{
		scripts = [];
		variables = new Map();
	}
}
