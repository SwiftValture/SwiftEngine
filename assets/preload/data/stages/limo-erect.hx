var LIB       = 'shared';
var DIR_ERECT = 'stages/limo/erect/';
var DIR_LIMO  = 'stages/limo/erect/';

var CAM_BF_X  = -200;
var CAM_BF_Y  = 0;
var CAM_DAD_X = 0;
var CAM_DAD_Y = 100;
var CAM_GF_X = 0;
var CAM_GF_Y = -350;

var colorShader;
var shootingStar;
var grpLimoDancers = null;
var mist1; var mist2; var mist3; var mist4; var mist5;
var fastCar;
var fastCarCanDrive = false;
var carResetTimer = null;
var shootingStarBeat = 0;
var shootingStarOffset = 2;
var _timer = 0.0;

function makeSparrow(x, y, path, scroll)
{
    var s = new FlxSprite(x, y);
    s.frames = Paths.getSparrowAtlas(path, LIB);
    s.scrollFactor.set(scroll, scroll);
    s.antialiasing = true;
    return s;
}

function makeMist(img, x, y, scroll, color, alpha, velX, scl)
{
    var m = new FlxBackdrop(Paths.image(DIR_ERECT + img, LIB), FlxAxes.X);
    m.setPosition(x, y);
    m.scrollFactor.set(scroll, scroll);
    m.blend = BlendMode.ADD;
    m.color = color;
    m.alpha = alpha;
    m.velocity.x = velX;
    if (scl != 1) m.scale.set(scl, scl);
    return m;
}

function create()
{
    stage.defaultCamZoom = 0.9;

    stage.gfVersion = 'gf-car';

    stage.cameraOffsetbfX  = CAM_BF_X;
    stage.cameraOffsetbfY  = CAM_BF_Y;
    stage.cameraOffsetDadX = CAM_DAD_X;
    stage.cameraOffsetDadY = CAM_DAD_Y;
    stage.cameraOffsetGfX = CAM_GF_X;
	stage.cameraOffsetGfY = CAM_GF_Y;

    colorShader = new AdjustColorShader();
    colorShader.data.hue.value = [-30];
    colorShader.data.saturation.value = [-20];
    colorShader.data.contrast.value = [0];
    colorShader.data.brightness.value = [-30];

    var solidCover = new FlxSprite().makeGraphic(1, 1, 0xFFFFFFFF);
    solidCover.scale.set(10000, 10000);
    solidCover.updateHitbox();
    solidCover.setPosition(-5000, -3000);
    solidCover.scrollFactor.set(0, 0);
    add(solidCover);

    var limoSunset = new FlxSprite(-634.5, -530).loadGraphic(Paths.image(DIR_ERECT + 'limo-sunset', LIB));
    limoSunset.scale.set(0.9, 0.9);
    limoSunset.scrollFactor.set(0.1, 0.1);
    limoSunset.antialiasing = true;
    add(limoSunset);

    mist5 = makeMist('mist-front', -650, -400, 0.2, 0xFFE7A480, 1, 100, 1.5);
    add(mist5);

    shootingStar = makeSparrow(200, 0, DIR_ERECT + 'shooting-star', 0.12);
    shootingStar.animation.addByPrefix('shooting star', 'shooting star', 24, false);
    shootingStar.animation.play('shooting star');
    shootingStar.blend = BlendMode.ADD;
    add(shootingStar);

    var bgLimo = makeSparrow(-200, 480, DIR_ERECT + 'bg-limo', 0.4);
    bgLimo.animation.addByPrefix('drive', 'background limo blue', 24, true);
    bgLimo.animation.play('drive');
    add(bgLimo);

    grpLimoDancers = new FlxTypedGroup();
	add(grpLimoDancers);

	for (i in 0...5)
	{
		var dancer = new BackgroundDancer((370 * i) + 130, bgLimo.y - 390);
		dancer.scrollFactor.set(0.4, 0.4);
		grpLimoDancers.add(dancer);
	}

    grpLimoDancers.forEach(function(dancer)
	{
		dancer.shader = colorShader;
	});

    mist4 = makeMist('mist-back', -650, -380, 0.6, 0xFF9c77c7, 1, 700, 1.5);
    add(mist4);
    mist3 = makeMist('mist-front', -650, -100, 0.8, 0xFFa7d9be, 0.5, 900, 1.5);
    add(mist3);
    add(gf);

    var limo = makeSparrow(-120, 520, DIR_ERECT + 'limo-drive', 1);
    limo.animation.addByPrefix('drive', 'Limo stage', 24, true);
    limo.animation.play('drive');
    add(limo);

    add(dad);
    add(boyfriend);

    mist1 = makeMist('mist-front', -650, -100, 1.1, 0xFFc6bfde, 0.4, 1700, 1.3);
    add(mist1);
    mist2 = makeMist('mist-back', -650, -100, 1.2, 0xFF6a4da1, 1, 2100, 1);
    add(mist2);

    fastCar = new FlxSprite(-12600, 160).loadGraphic(Paths.image(DIR_LIMO + 'fast-car', LIB));
    fastCar.scrollFactor.set(1, 1);
    fastCar.antialiasing = true;
    fastCar.shader = colorShader;
    add(fastCar);

    resetFastCar();
}


function placeFeet(c, fx, fy)
{
    if (c == null) return;
    c.x = fx - c.width / 2;
    c.y = fy - c.height;
}

function positionCharacters(d, g, b, gfName)
{
    placeFeet(g, 787, 779);
    placeFeet(d, 329.5, 683);
    placeFeet(b, 1217.5, 540);

    for (c in [d, g, b])
    {
        if (c == null) continue;
        c.shader = colorShader;

        if (c.isAdobeCharacter)
        {
            try { Reflect.setProperty(c, 'useRenderTexture', true); } catch (e:Dynamic) {}
        }
    }
}

function update(elapsed, inCutscene)
{
    _timer += elapsed;
    mist1.y = 100 + (Math.sin(_timer) * 200);
    mist2.y = 0 + (Math.sin(_timer * 0.8) * 100);
    mist3.y = -20 + (Math.sin(_timer * 0.5) * 200);
    mist4.y = -180 + (Math.sin(_timer * 0.4) * 300);
    mist5.y = -450 + (Math.sin(_timer * 0.2) * 150);
}

function beatHit(curBeat)
{
    grpLimoDancers.forEach(function(dancer)
	{
		dancer.dance();
	});

    if (FlxG.random.bool(10) && fastCarCanDrive)
        fastCarDrive();

    if (FlxG.random.bool(10) && curBeat > (shootingStarBeat + shootingStarOffset))
        doShootingStar(curBeat);
}

function doShootingStar(beat)
{
    shootingStar.x = FlxG.random.int(50, 900);
    shootingStar.y = FlxG.random.int(-10, 20);
    shootingStar.flipX = FlxG.random.bool(50);
    shootingStar.animation.play('shooting star', true);

    shootingStarBeat = beat;
    shootingStarOffset = FlxG.random.int(4, 8);
}

function resetFastCar()
{
    if (carResetTimer != null)
    {
        carResetTimer.cancel();
        carResetTimer = null;
    }

    fastCar.x = -12600;
    fastCar.y = FlxG.random.int(350, 380);
    fastCar.velocity.x = 0;
    fastCarCanDrive = true;
}

function fastCarDrive()
{
    FlxG.sound.play(Paths.sound('carPass' + FlxG.random.int(0, 1)), 0.7);

    fastCar.velocity.x = FlxG.random.int(170, 220) * 3;
    fastCarCanDrive = false;

    carResetTimer = new FlxTimer().start(2, function(t)
    {
        carResetTimer = null;
        resetFastCar();
    });
}

function onRestart()
{
    resetFastCar();
    shootingStarBeat = 0;
    shootingStarOffset = 2;
}
