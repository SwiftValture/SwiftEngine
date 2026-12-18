var backspikes;
var school;
var backspike;
var street;
var wiggle;
var colorShader = null;

function create()
{
	stage.gfVersion = 'gf-pixel';

	stage.isPixel = true;
	stage.introSuffix = '-pixel';
	stage.introScale = daPixelZoom;
	stage.introSprites = ['weeb/pixelUI/ready-pixel', 'weeb/pixelUI/set-pixel', 'weeb/pixelUI/date-pixel'];
	stage.cameraOffsetGfX = -330;
	stage.cameraOffsetGfY = -200;
	stage.cameraOffsetbfX = -100;
	stage.cameraOffsetbfY = -150;
	PlayState.gameOverCharacter = 'bf-pixel-dead';
	PlayState.gameOverSuffix = '-pixel';
	stage.defaultCamZoom = 1;

	backspikes = new FlxSprite(-842, -180);
	backspikes.loadGraphic(Paths.image('stages/school/erect/evil/weebBackSpikes'));
	backspikes.antialiasing = false;
	backspikes.scale.set(6, 6);
	backspikes.scrollFactor.set(0.5, 0.5);
	backspikes.updateHitbox();
	add(backspikes);

	school = new FlxSprite(-816, -38);
	school.loadGraphic(Paths.image('stages/school/erect/evil/weebSchool'));
	school.antialiasing = false;
	school.scale.set(6, 6);
	school.scrollFactor.set(0.75, 0.75);
	school.updateHitbox();
	add(school);

	backspike = new FlxSprite(1416, 464);
	backspike.loadGraphic(Paths.image('stages/school/erect/evil/backSpike'));
	backspike.antialiasing = false;
	backspike.scale.set(6, 6);
	backspike.scrollFactor.set(0.85, 0.85);
	backspike.updateHitbox();
	add(backspike);

	street = new FlxSprite(-662, 6);
	street.loadGraphic(Paths.image('stages/school/erect/evil/weebStreet'));
	street.antialiasing = false;
	street.scale.set(6, 6);
	street.updateHitbox();
	add(street);

	wiggle = new WiggleEffect();
	wiggle.waveSpeed = 2 * 0.8;
	wiggle.waveFrequency = 4 * 0.4;
	wiggle.waveAmplitude = 0.011;
	wiggle.pixelSize = 1;
	wiggle.effectType = WiggleEffectType.DREAMY;

	for (i in [backspikes, school, backspike, street])
		i.shader = wiggle.shader;

	colorShader = new AdjustColorShader();
	colorShader.hue.value = [-15];
	colorShader.saturation.value = [-5];
	colorShader.contrast.value = [0];
	colorShader.brightness.value = [-20];
}

function update(elapsed, inCutscene)
{
	wiggle.update(elapsed);
}

function positionCharacters(dad, gf, boyfriend, gfName)
{
	if (dad.curCharacter == 'senpai' || dad.curCharacter == 'senpai-angry')
	{
		dad.cameraOffsetX = -250;
		dad.cameraOffsetY = -330;
	}

	var evilTrail = new FlxTrail(dad, null, 4, 24, 0.3, 0.069);
	add(evilTrail);

	boyfriend.x += 200;
	boyfriend.y += 220;
	gf.x += 180;
	gf.y += 300;

	stage.cameraOffsetbfX = -150;
	stage.cameraOffsetbfY = -150;
}

function finishSetup(gf, dad, boyfriend)
{
	gf.shader = colorShader;
	dad.shader = colorShader;
	boyfriend.shader = colorShader;
}
