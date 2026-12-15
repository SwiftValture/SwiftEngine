function onNextSong(next)
{
	var blackShit = new FlxSprite(-FlxG.width * FlxG.camera.zoom, -FlxG.height * FlxG.camera.zoom).makeGraphic(FlxG.width * 3, FlxG.height * 3, FlxColor.BLACK);
	blackShit.scrollFactor.set();
	add(blackShit);
	camHUD.visible = false;
	setInCutscene(true);

	FlxG.sound.play(Paths.sound('Lights_Shut_off'), 1, false, null, true, function()
	{
		next();
	});

	return true;
}
