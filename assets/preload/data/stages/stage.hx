function create()
{
	stage.defaultCamZoom = 0.9;

	var bg = new BGSprite('stages/stage/stageback', -600, -200, 0.9, 0.9);
	add(bg);

	var stageFront = new FlxSprite(-650, 600).loadGraphic(Paths.image('stages/stage/stagefront'));
	stageFront.setGraphicSize(Std.int(stageFront.width * 1.1));
	stageFront.updateHitbox();
	stageFront.antialiasing = true;
	stageFront.scrollFactor.set(0.9, 0.9);
	stageFront.active = false;
	add(stageFront);

	var stageCurtains = new FlxSprite(-500, -300).loadGraphic(Paths.image('stages/stage/stagecurtains'));
	stageCurtains.setGraphicSize(Std.int(stageCurtains.width * 0.9));
	stageCurtains.updateHitbox();
	stageCurtains.antialiasing = true;
	stageCurtains.scrollFactor.set(1.3, 1.3);
	stageCurtains.active = false;
	add(stageCurtains);
}
