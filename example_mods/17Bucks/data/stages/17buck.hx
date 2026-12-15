function create()
{
	stage.defaultCamZoom = 0.8;

	var bg = new FlxSprite().makeGraphic(4400, 4400, FlxColor.WHITE);
	bg.screenCenter();
	bg.cameras = [camGame];
	bg.scrollFactor.set();
	add(bg);

	for (i in [gf, dad, boyfriend])
		add(i);

	boyfriend.setPosition(770, 140);
	dad.setPosition(100, 120);
	gf.setPosition(405, 140);
}
