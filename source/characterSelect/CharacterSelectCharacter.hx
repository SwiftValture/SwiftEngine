package characterSelect;

import animate.FlxAnimate;
import animate.FlxAnimateFrames;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxTimer;
import song.Conductor;
import scripting.ScriptHandler;

class CharacterSelectCharacter extends FlxAnimate
{
	var scripts:ScriptHandler;

	public function new(?scriptPath:String)
	{
		super(0, 0);
		applyStageMatrix = true;
		antialiasing = true;

		if (scriptPath != null)
		{
			scripts = new ScriptHandler();
			scripts.set('character', this);
			scripts.set('Paths', Paths);
			scripts.set('FlxAnimateFrames', FlxAnimateFrames);
			scripts.set('FlxG', FlxG);
			scripts.set('FlxSprite', FlxSprite);
			scripts.set('FlxTween', FlxTween);
			scripts.set('FlxEase', FlxEase);
			scripts.set('FlxTimer', FlxTimer);
			scripts.set('Conductor', Conductor);
			scripts.loadFile(scriptPath, scriptPath);
		}
	}

	public var curAnimName:String = "";
	public var finishedAnim:Bool = true;
	public var animationEndCallback:Dynamic = null;

	public function addAnimationByLabel(name:String, label:String, fps:Float = 24, loop:Bool = false, offset:Int = 0):Void
		anim.addByFrameLabel(name, label, fps, loop);

	public function playAnim(name:String, force:Bool = true):Void
	{
		curAnimName = name;
		finishedAnim = false;
		anim.play(name, force);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (!finishedAnim && anim.curAnim != null && anim.curAnim.finished)
		{
			finishedAnim = true;
			if (animationEndCallback != null)
				animationEndCallback(curAnimName);
		}
	}

	public static function atlasPath(key:String):String
		return StringTools.replace(Paths.image(key), '.png', '');

	public function loadAtlasKey(key:String):Void
		frames = FlxAnimateFrames.fromAnimate(atlasPath(key));

	public function setup():Void
		call('setup');

	public function playEnter():Void
		call('playEnter');

	public function playIdle():Void
		call('playIdle');

	public function playConfirm():Void
		call('playConfirm');

	public function playCancel():Void
		call('playCancel');

	public function playExit():Void
		call('playExit');

	inline function call(name:String):Void
	{
		if (scripts != null)
			scripts.call(name);
	}

	override public function destroy():Void
	{
		if (scripts != null)
		{
			scripts.destroy();
			scripts = null;
		}
		super.destroy();
	}
}
