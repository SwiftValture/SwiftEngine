function onIntro()
{
	var blackScreen = new FlxSprite(0, 0).makeGraphic(Std.int(FlxG.width * 2), Std.int(FlxG.height * 2), FlxColor.BLACK);
	blackScreen.scrollFactor.set();
	add(blackScreen);
	camHUD.visible = false;

	new FlxTimer().start(0.1, function(tmr)
	{
		remove(blackScreen);
		FlxG.sound.play(Paths.sound('Lights_Turn_On'));
		camFollow.y = -2050;
		camFollow.x += 200;
		FlxG.camera.focusOn(camFollow.getPosition());
		FlxG.camera.zoom = 1.5;

		new FlxTimer().start(0.8, function(tmr2)
		{
			camHUD.visible = true;
			FlxTween.tween(FlxG.camera, {zoom: defaultCamZoom}, 2.5, {
				ease: FlxEase.quadInOut,
				onComplete: function(twn)
				{
					startCountdown();
				}
			});
		});
	});

	return true;
}
