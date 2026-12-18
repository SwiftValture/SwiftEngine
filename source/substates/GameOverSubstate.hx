package substates;

import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSubState;
import flixel.math.FlxPoint;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import haxe.display.Display.Package;
import ui.PreferencesMenu;
import editors.AnimationDebug;
import characters.Boyfriend;
import characters.Character;
import song.Conductor;
import states.FreeplayState;
import states.LoadingState;
import states.PlayState;
import states.StoryMenuState;

class GameOverSubstate extends MusicBeatSubstate
{
	var bf:Boyfriend;
	var camFollow:FlxObject;

	var stageSuffix:String = "";
	var randomGameover:Int = 1;

	public function new(x:Float, y:Float)
	{
		var daBf:String = PlayState.gameOverCharacter != null ? PlayState.gameOverCharacter : 'bf';
		stageSuffix = PlayState.gameOverSuffix;

		super();

		Conductor.songPosition = 0;

		bf = new Boyfriend(x, y, daBf);

		if (!bf.animation.exists('firstDeath') && Character.getCharacterList().indexOf(daBf + '-dead') != -1)
		{
			daBf = daBf + '-dead';
			bf = new Boyfriend(x, y, daBf);
		}

		add(bf);

		trace('GameOver: character=' + daBf + ' (' + bf.curCharacter + ') suffix="' + stageSuffix + '" firstDeath=' + bf.animation.exists('firstDeath')
			+ ' pos=' + x + '/' + y);

		camFollow = new FlxObject(bf.getGraphicMidpoint().x, bf.getGraphicMidpoint().y, 1, 1);
		add(camFollow);

		FlxG.sound.play(Paths.sound('fnf_loss_sfx' + stageSuffix));
		Conductor.changeBPM(100);

		FlxG.camera.scroll.set();
		FlxG.camera.target = null;

		bf.playAnim('firstDeath');

		var randomCensor:Array<Int> = [];

		if (PreferencesMenu.getPref('censor-naughty'))
			randomCensor = PlayState.gameOverVoiceCensor;

		randomGameover = FlxG.random.int(1, PlayState.gameOverVoiceCount, randomCensor);
	}

	var playingDeathSound:Bool = false;

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (controls.ACCEPT)
		{
			endBullshit();
		}

		if (controls.BACK)
		{
			PlayState.deathCounter = 0;
			PlayState.seenCutscene = false;
			FlxG.sound.music.stop();

			if (PlayState.isStoryMode)
				FlxG.switchState(new StoryMenuState());
			else
				FlxG.switchState(new FreeplayState());
		}

		#if debug
		if (FlxG.keys.justPressed.EIGHT)
			FlxG.switchState(new AnimationDebug(bf.curCharacter));
		#end

		if (bf.animation.curAnim.name == 'firstDeath' && bf.animation.curAnim.curFrame == 12)
		{
			FlxG.camera.follow(camFollow, LOCKON, 0.01);
		}

		if (PlayState.gameOverVoice != null)
		{
			if (bf.animation.curAnim.name == 'firstDeath' && bf.animation.curAnim.finished && !playingDeathSound)
			{
				playingDeathSound = true;

				bf.startedDeath = true;
				coolStartDeath(0.2);

				FlxG.sound.play(Paths.sound(PlayState.gameOverVoice + randomGameover), 1, false, null, true, function()
				{
					if (!isEnding)
						FlxG.sound.music.fadeIn(4, 0.2, 1);
				});
			}
		}
		else if (bf.animation.curAnim.name == 'firstDeath' && bf.animation.curAnim.finished)
		{
			bf.startedDeath = true;
			coolStartDeath();
		}

		if (FlxG.sound.music.playing)
		{
			Conductor.songPosition = FlxG.sound.music.time;
		}
	}

	private function coolStartDeath(?vol:Float = 1):Void
	{
		if (!isEnding)
			FlxG.sound.playMusic(Paths.music('gameOver' + stageSuffix), vol);
	}

	override function beatHit()
	{
		super.beatHit();

		FlxG.log.add('beat');
	}

	var isEnding:Bool = false;

	function endBullshit():Void
	{
		if (!isEnding)
		{
			isEnding = true;
			bf.playAnim('deathConfirm', true);
			FlxG.sound.music.stop();
			FlxG.sound.play(Paths.music('gameOverEnd' + stageSuffix));
			new FlxTimer().start(0.7, function(tmr:FlxTimer)
			{
				FlxG.camera.fade(FlxColor.BLACK, 2, false, function()
				{
					var ps = PlayState.instance;
					if (ps != null)
					{
						ps.restartSong(true);
						close();
					}
					else
						LoadingState.loadAndSwitchState(new PlayState());
				});
			});
		}
	}
}
