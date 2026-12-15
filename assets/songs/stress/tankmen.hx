var men = [];
var layer = null;
var tankFrames = null;

function create()
{
	PlayState.gameOverCharacter = 'bf-holding-gf-dead';

	if (gf.curCharacter != 'pico-speaker')
		return;

	layer = stage.data.tankmanLayer;
	if (layer == null)
	{
		layer = new FlxTypedGroup();
		add(layer);
	}

	tankFrames = Paths.getSparrowAtlas('stages/tank/tankmanKilled1');

	spawn(10, true, 20, 600);

	for (n in gf.animationNotes)
	{
		if (FlxG.random.bool(16))
			spawn(n[0], n[1] < 2, 500, 200 + FlxG.random.int(50, 100));
	}
}

function spawn(strumTime, right, x, y)
{
	var s = new FlxSprite(x, y);
	s.frames = tankFrames;
	s.antialiasing = true;
	s.animation.addByPrefix('run', 'tankman running', 24, true);
	s.animation.addByPrefix('shot', 'John Shot ' + FlxG.random.int(1, 2), 24, false);
	s.animation.play('run');
	s.animation.curAnim.curFrame = FlxG.random.int(0, s.animation.curAnim.numFrames - 1);
	s.setGraphicSize(Std.int(s.width * 0.8));
	s.updateHitbox();
	s.flipX = right;
	layer.add(s);

	men.push({
		spr: s,
		t: strumTime,
		right: right,
		speed: FlxG.random.float(0.6, 1),
		off: FlxG.random.float(50, 200)
	});
}

function update(elapsed)
{
	if (layer == null)
		return;

	var t = Conductor.getTimeWithDelta();

	for (m in men)
	{
		var s = m.spr;
		if (!s.alive)
			continue;

		s.visible = !(s.x >= FlxG.width * 1.2 || s.x <= FlxG.width * -0.5);

		if (s.animation.curAnim.name == 'run')
		{
			var end = (FlxG.width * 0.74) + m.off;

			if (m.right)
			{
				end = (FlxG.width * 0.02) - m.off;
				s.x = end + (t - m.t) * m.speed;
			}
			else
				s.x = end - (t - m.t) * m.speed;
		}

		if (t > m.t && s.animation.curAnim.name != 'shot')
		{
			s.animation.play('shot', true);

			if (m.right)
				s.offset.set(300, 200);
		}

		if (s.animation.curAnim.name == 'shot' && s.animation.curAnim.finished)
			s.kill();
	}
}
