package gameplay;

import flixel.FlxG;
import flixel.FlxSprite;
import ui.PreferencesMenu;
import states.PlayState;

class NoteSplash extends FlxSprite
{
	public function new(x:Float, y:Float, noteData:Int = 0):Void
	{
		super(x, y);

		var pixel:Bool = PlayState.pixelStage;
		frames = Paths.getSparrowAtlas(pixel ? 'game/notesplashes/splashPixel' : 'game/notesplashes/noteSplashes');

		animation.addByPrefix('note1-0', 'note impact 1  blue', 24, false);
		animation.addByPrefix('note2-0', 'note impact 1 green', 24, false);
		animation.addByPrefix('note0-0', 'note impact 1 purple', 24, false);
		animation.addByPrefix('note3-0', 'note impact 1 red', 24, false);
		animation.addByPrefix('note1-1', 'note impact 2 blue', 24, false);
		animation.addByPrefix('note2-1', 'note impact 2 green', 24, false);
		animation.addByPrefix('note0-1', 'note impact 2 purple', 24, false);
		animation.addByPrefix('note3-1', 'note impact 2 red', 24, false);

		animation.finishCallback = function(_:String) kill();
		antialiasing = !pixel;

		setupNoteSplash(x, y, noteData);
	}

	public function setupNoteSplash(x:Float, y:Float, noteData:Int = 0)
	{
		setPosition(x, y);
		alpha = 0.6;
		animation.play('note' + noteData + '-' + FlxG.random.int(0, 1), true);
		animation.curAnim.frameRate = 24 + FlxG.random.int(-2, 2);
		updateHitbox();
		offset.set(width * 0.3, height * 0.3);
		visible = PreferencesMenu.getPref('show splashes');
	}
}
