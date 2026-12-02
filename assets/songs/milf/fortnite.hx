function create()
{
	// setCameraOffset('dad', -25, 200);
	// setCameraOffset('boyfriend', 25, 0);
}

function beatHit(curBeat)
{
	if (curBeat >= 168 && curBeat < 200 && FlxG.camera.zoom < 1.35)
	{
		cameraBopZoom += 0.015;
		camHUD.zoom += 0.03;
	}
}
