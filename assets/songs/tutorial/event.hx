var lastRightSide = null;
var camZoomTween = null;

function create()
{
	gf.visible = false;
	dad.setPosition(gf.x, gf.y);
}

function beatHit(curBeat)
{
	if (curBeat % 16 == 15 && curBeat > 16 && curBeat < 48)
	{
		boyfriend.playAnim('hey', true);
		dad.playAnim('cheer', true);
	}
}

function onOpponentHit(note)
{
	setCamZooming(false);
}

function onCameraMove()
{
	if (lastRightSide == PlayState.instance.cameraRightSide)
		return;

	lastRightSide = PlayState.instance.cameraRightSide;

	if (lastRightSide)
	{
		tweenCamIn();
	}
	else
	{
		tweenCamOut();
	}
}

function tweenCamIn()
{
	if (camZoomTween != null)
		camZoomTween.cancel();
	camZoomTween = FlxTween.tween(cameraZoomTarget, {zoom: 1.3}, (Conductor.stepCrochet * 4 / 1000), {ease: FlxEase.elasticInOut});
}

function tweenCamOut()
{
	if (camZoomTween != null)
		camZoomTween.cancel();
	camZoomTween = FlxTween.tween(cameraZoomTarget, {zoom: 0.9}, (Conductor.stepCrochet * 4 / 1000), {ease: FlxEase.elasticInOut});
}
