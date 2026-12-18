// var pixelSize = 2;
// var pixelShader = null;
function onIntro()
{
	if (songName != 'senpai' && songName != 'roses' && songName != 'thorns')
		return false;

	var lines = CoolUtil.coolTextFile(Paths.txt(songName + '/' + songName + 'Dialogue'));

	var box = createDialogue(lines);

	var black = new FlxSprite(-100, -100).makeGraphic(FlxG.width * 2, FlxG.height * 2, FlxColor.BLACK);
	black.scrollFactor.set();
	add(black);

	var red = new FlxSprite(-100, -100).makeGraphic(FlxG.width * 2, FlxG.height * 2, FlxColor.fromRGB(255, 27, 49));
	red.scrollFactor.set();

	var senpaiEvil = new FlxSprite();
	senpaiEvil.frames = Paths.getSparrowAtlas('weeb/senpaiCrazy');
	senpaiEvil.animation.addByPrefix('idle', 'Senpai Pre Explosion', 24, false);
	senpaiEvil.setGraphicSize(Std.int(senpaiEvil.width * daPixelZoom));
	senpaiEvil.scrollFactor.set();
	senpaiEvil.updateHitbox();
	senpaiEvil.screenCenter();
	senpaiEvil.x += senpaiEvil.width / 5;

	camFollow.setPosition(camPos.x, camPos.y);

	if (songName == 'roses' || songName == 'thorns')
	{
		remove(black);

		if (songName == 'thorns')
		{
			add(red);
			camHUD.visible = false;
		}
		else
			FlxG.sound.play(Paths.sound('ANGRY'));
	}

	var introDone = false;
	var dieSound = null;
	var timers = [];

	var finishIntro = function(skipped)
	{
		if (introDone)
			return;
		introDone = true;
		setSkip(null, null);

		if (skipped)
		{
			for (t in timers)
				t.cancel();
			if (dieSound != null)
				dieSound.stop();
			FlxG.camera.stopFX();
		}

		remove(black);
		remove(red);
		remove(senpaiEvil);
		camHUD.visible = true;

		playDialogue(box);
	};

	setInCutscene(true);
	setSkip('Cutscene', function() finishIntro(true));

	timers.push(new FlxTimer().start(0.3, function(tmr)
	{
		black.alpha -= 0.15;

		if (black.alpha > 0)
		{
			tmr.reset(0.3);
			return;
		}

		remove(black);

		if (songName == 'thorns')
		{
			add(senpaiEvil);
			senpaiEvil.alpha = 0;

			timers.push(new FlxTimer().start(0.3, function(swagTimer)
			{
				senpaiEvil.alpha += 0.15;

				if (senpaiEvil.alpha < 1)
				{
					swagTimer.reset();
					return;
				}

				senpaiEvil.animation.play('idle');
				dieSound = FlxG.sound.play(Paths.sound('Senpai_Dies'), 1, false, null, true, function()
				{
					if (introDone)
						return;
					remove(senpaiEvil);
					remove(red);
					FlxG.camera.fade(FlxColor.WHITE, 0.01, true, function()
					{
						finishIntro(false);
					}, true);
				});

				timers.push(new FlxTimer().start(3.2, function(deadTime)
				{
					if (!introDone)
						FlxG.camera.fade(FlxColor.WHITE, 1.6, false);
				}));
			}));
		}
		else
			finishIntro(false);
	}));

	return true;
}
/*
	function create()
	{
	if (stage == null || !stage.isPixel)
		return;

	pixelShader = PixelPerfect.camera(camHUD, pixelSize);
	camHUD.pixelPerfectRender = true;
	}

	function update(elapsed)
	{
	if (pixelShader == null)
		return;

	pixelShader.uPixelSize.value = [pixelSize * camHUD.zoom];
	}
 */
