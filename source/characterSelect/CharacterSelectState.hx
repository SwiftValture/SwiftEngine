package characterSelect;

import animate.FlxAnimate;
import animate.FlxAnimateFrames;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.math.FlxPoint;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxTimer;
import haxe.Json;
import openfl.filters.ShaderFilter;
import openfl.utils.Assets as OpenFlAssets;
import shaderslmfao.BlueFadeShader;
import song.Conductor;
import states.FreeplayState;
import backend.ModManager;
import states.MusicBeatState;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

using StringTools;

typedef CharacterSelectGroup =
{
	player:CharacterSelectCharacter,
	partner:CharacterSelectCharacter,
	freeplayCharacter:String,
	position:Array<Int>
}

class CharacterSelectState extends MusicBeatState
{
	public static var persistentCharacter:String = "bf";

	public static var freeplayCharacter:String = null;

	final characterSelectSong:String = "stayFunky";
	final characterSelectSongVolume:Float = 1;
	final characterSelectSongBpm:Float = 90;

	var titleBar:FlxAnimate;
	var speakers:FlxAnimate;

	var dipshitDarkBack:FlxSprite;
	var dipshitBacking:FlxSprite;
	var chooseDipshit:FlxSprite;
	var dipshitBlur:FlxSprite;

	var fadeShader:BlueFadeShader = new BlueFadeShader(1);

	var camFollowFinal:FlxObject;
	var camFollow:FlxPoint = new FlxPoint(1280 / 2, 720 / 2);
	var camShift:FlxPoint = new FlxPoint();
	final camMoveDistance:Float = 8;

	var characterGroup:FlxSpriteGroup = new FlxSpriteGroup();

	var blockingSelection:Bool = false;
	var canAccept:Bool = false;
	var canReverse:Bool = false;
	var reverseTime:Float = 0;

	var characters:Map<String, CharacterSelectGroup> = new Map<String, CharacterSelectGroup>();
	var characterPositions:Map<String, String> = new Map<String, String>();
	var curCharacter:String = "";
	var characterTitle:FlxSprite;

	var characterGrid:CharacterGrid;

	var curGridPosition:Array<Int> = [1, 1];

	var gridWidth:Int = 3;
	var gridHeight:Int = 3;

	var denyCount:Int = 0;
	var skipIdleCount:Int = 0;
	var reverseCount:Int = 0;

	var removeList:Array<String> = [];

	var repeatDelayX:Int = 0;
	var repeatDelayY:Int = 0;

	var cursorMoveSoundLockout:Float = 0;

	var finalTimer:FlxTimer;
	var initialPlayerTimer:FlxTimer;
	var initialPartnerTimer:FlxTimer;

	public function new()
	{
		super();
		transIn = null;
		transOut = null;
	}

	public static function assetExists(path:String):Bool
	{
		#if sys
		if (FileSystem.exists(path))
			return true;
		#end
		return OpenFlAssets.exists(path);
	}

	override function create():Void
	{
		Conductor.bpmChangeMap = [];

		camFollowFinal = new FlxObject(0, 0, 1, 1);
		add(camFollowFinal);
		camFollowFinal.screenCenter();

		camFollow.y -= 150;
		fadeShader.fadeVal = 0;
		FlxTween.tween(fadeShader, {fadeVal: 1}, 0.8, {ease: FlxEase.quadOut});
		FlxTween.tween(camFollow, {y: camFollow.y + 150}, 1.5, {ease: FlxEase.expoOut});
		FlxG.camera.follow(camFollowFinal, LOCKON);
		FlxG.camera.filters = [new ShaderFilter(fadeShader.shader)];

		addCharacter("locked", "LockedPlayerCharacterSelect", null, null, [-1, -1]);
		loadCharacters();

		startSong();

		var bg:FlxSprite = new FlxSprite(-153, -140).loadGraphic(Paths.image("menu/characterSelect/charSelectBG"));
		bg.scrollFactor.set(0.1, 0.1);
		add(bg);

		var crowd = makeAtlas("menu/characterSelect/crowd", 0.3);
		if (crowd != null)
		{
			add(crowd);
			playFull(crowd, "menu/characterSelect/crowd", true);
		}

		var stageSpr:FlxSprite = new FlxSprite(-40, 391);
		stageSpr.frames = Paths.getSparrowAtlas("menu/characterSelect/charSelectStage");
		stageSpr.animation.addByPrefix("idle", "stage full instance 1", 24, true);
		stageSpr.animation.play("idle");
		add(stageSpr);

		var curtains:FlxSprite = new FlxSprite(-47, -49).loadGraphic(Paths.image("menu/characterSelect/curtains"));
		curtains.scrollFactor.set(1.4, 1.4);
		add(curtains);

		titleBar = makeAtlas("menu/characterSelect/bar", 0);
		if (titleBar != null)
		{
			titleBar.blend = MULTIPLY;
			add(titleBar);
			playFull(titleBar, "menu/characterSelect/bar", true);
			titleBar.y += 80;
			FlxTween.tween(titleBar, {y: titleBar.y - 80}, 1.3, {ease: FlxEase.expoOut});
		}

		var charLight:FlxSprite = new FlxSprite(800, 250).loadGraphic(Paths.image('menu/characterSelect/charLight'));
		add(charLight);

		var charLightGF:FlxSprite = new FlxSprite(180, 240).loadGraphic(Paths.image('menu/characterSelect/charLight'));
		add(charLightGF);

		add(characterGroup);

		speakers = makeAtlas("menu/characterSelect/charSelectSpeakers", 1.8);
		if (speakers != null)
		{
			add(speakers);
			playFull(speakers, "menu/characterSelect/charSelectSpeakers", false);
		}

		var fgBlur:FlxSprite = new FlxSprite(-125, 170).loadGraphic(Paths.image('menu/characterSelect/foregroundBlur'));
		fgBlur.blend = MULTIPLY;
		add(fgBlur);

		dipshitDarkBack = new FlxSprite(426, -13).loadGraphic(Paths.image('menu/characterSelect/dipshitDarkBack'));
		dipshitDarkBack.scrollFactor.set();
		dipshitDarkBack.y += 200;
		dipshitDarkBack.alpha = 0.5;
		FlxTween.tween(dipshitDarkBack, {y: dipshitDarkBack.y - 200}, 1, {ease: FlxEase.expoOut});
		add(dipshitDarkBack);

		dipshitBlur = new FlxSprite(419, -65);
		dipshitBlur.frames = Paths.getSparrowAtlas("menu/characterSelect/dipshitBlur");
		dipshitBlur.animation.addByPrefix('idle', "CHOOSE vertical offset instance 1", 24, true);
		dipshitBlur.blend = ADD;
		dipshitBlur.scrollFactor.set();
		dipshitBlur.animation.play("idle");
		dipshitBlur.y += 220;
		FlxTween.tween(dipshitBlur, {y: dipshitBlur.y - 220}, 1.2, {ease: FlxEase.expoOut});
		add(dipshitBlur);

		dipshitBacking = new FlxSprite(423, -17);
		dipshitBacking.frames = Paths.getSparrowAtlas("menu/characterSelect/dipshitBacking");
		dipshitBacking.animation.addByPrefix('idle', "CHOOSE horizontal offset instance 1", 24, true);
		dipshitBacking.blend = ADD;
		dipshitBacking.scrollFactor.set();
		dipshitBacking.animation.play("idle");
		dipshitBacking.y += 210;
		FlxTween.tween(dipshitBacking, {y: dipshitBacking.y - 210}, 1.1, {ease: FlxEase.expoOut});
		add(dipshitBacking);

		chooseDipshit = new FlxSprite(426, -13).loadGraphic(Paths.image('menu/characterSelect/chooseDipshit'));
		chooseDipshit.scrollFactor.set();
		chooseDipshit.y += 200;
		FlxTween.tween(chooseDipshit, {y: chooseDipshit.y - 200}, 1, {ease: FlxEase.expoOut});
		add(chooseDipshit);

		characterTitle = new FlxSprite();
		characterTitle.scrollFactor.set();
		add(characterTitle);

		characterGrid = new CharacterGrid(480, 200, gridWidth, gridHeight, characters);
		characterGrid.scrollFactor.set();

		switch (gridHeight)
		{
			case 1 | 2 | 3:
			default:
				characterGrid.y -= 80;

				chooseDipshit.setGraphicSize(chooseDipshit.frameWidth, chooseDipshit.frameHeight + (110 * (gridHeight - 4)));
				chooseDipshit.updateHitbox();

				for (spr in [dipshitBacking, dipshitBlur, dipshitDarkBack])
				{
					spr.scale.set(chooseDipshit.scale.x, chooseDipshit.scale.y);
					spr.updateHitbox();
				}
		}

		if (!characters.exists(persistentCharacter))
		{
			persistentCharacter = "bf";
			if (!characters.exists(persistentCharacter))
			{
				for (key in characters.keys())
				{
					if (key != "locked")
					{
						persistentCharacter = key;
						break;
					}
				}
			}
		}

		if (!characters.exists(persistentCharacter))
		{
			trace('CharacterSelect: keine Charaktere gefunden, pruefe assets/data/characterSelect/*.json');
			persistentCharacter = "locked";
		}

		characterGrid.y += 230;
		characterGrid.select(characters.get(persistentCharacter).position);
		FlxTween.tween(characterGrid, {y: characterGrid.y - 230}, 1, {ease: FlxEase.expoOut});
		add(characterGrid);

		curGridPosition = characters.get(persistentCharacter).position.copy();
		changeGridPos([0, 0], true);

		changeCharacter(persistentCharacter, true);

		characterTitle.y += 80;
		FlxTween.tween(characterTitle, {y: characterTitle.y - 80}, 1.3, {ease: FlxEase.expoOut});

		new FlxTimer().start(0.5, function(t)
		{
			canAccept = true;
		});

		super.create();
	}

	function loadCharacters():Void
	{
		var prefix:String = "data/characterSelect/";
		var entries:Map<String, String> = new Map<String, String>();

		for (a in OpenFlAssets.list(TEXT))
		{
			var i = a.indexOf(prefix);
			if (i == -1 || !a.endsWith(".json"))
				continue;
			var rest = a.substr(i + prefix.length);
			if (rest.indexOf("/") != -1)
				continue;
			entries.set(rest.substr(0, rest.length - 5), OpenFlAssets.getText(a));
		}

		#if sys
		if (FileSystem.exists("mods") && FileSystem.isDirectory("mods"))
		{
			for (mod in FileSystem.readDirectory("mods"))
			{
				var dir = 'mods/$mod/data/characterSelect';
				if (!FileSystem.exists(dir) || !FileSystem.isDirectory(dir))
					continue;
				for (f in FileSystem.readDirectory(dir))
				{
					if (f.endsWith(".json"))
						entries.set(f.substr(0, f.length - 5), File.getContent('$dir/$f'));
				}
			}
		}
		#end

		var names = [for (k in entries.keys()) k];
		names.sort(function(a, b) return a < b ? -1 : (a > b ? 1 : 0));
		trace('CharacterSelect: ${names.length} JSON gefunden: $names');

		var usedPositions:Array<Array<Int>> = [];
		final MAX_GRID_WIDTH:Int = 3;
		var curGridPosX:Int = 0;
		var curGridPosY:Int = 0;

		for (name in names)
		{
			var charJson:Dynamic;
			try
			{
				charJson = Json.parse(entries.get(name));
			}
			catch (e:Dynamic)
			{
				trace('CharacterSelect: JSON "$name" ist kaputt: $e');
				continue;
			}

			var id:String = charJson.id != null ? charJson.id : name.toLowerCase();

			var charPos:Array<Int> = [0, 0];
			if (charJson.position != null)
				charPos = [Std.int(charJson.position[0]), Std.int(charJson.position[1])];

			if (charPos[0] >= MAX_GRID_WIDTH || charPos[0] < 0)
				charPos[0] = 0;
			if (charPos[1] < 0)
				charPos[1] = 0;
			if (charPos[1] >= gridHeight)
				gridHeight = charPos[1] + 1;

			var taken:Bool = false;
			for (usedPos in usedPositions)
			{
				if (usedPos[0] == charPos[0] && usedPos[1] == charPos[1])
				{
					taken = true;
					break;
				}
			}

			if (taken)
			{
				var repositioned:Bool = false;
				while (!repositioned)
				{
					repositioned = true;
					for (usedPos in usedPositions)
					{
						if (usedPos[0] == curGridPosX && usedPos[1] == curGridPosY)
						{
							curGridPosX++;
							if (curGridPosX >= MAX_GRID_WIDTH)
							{
								curGridPosX = 0;
								curGridPosY++;
								if (curGridPosY >= gridHeight)
									gridHeight++;
							}
							repositioned = false;
							break;
						}
					}
				}
				charPos = [curGridPosX, curGridPosY];
			}

			usedPositions.push([charPos[0], charPos[1]]);

			addCharacter(id, charJson.playerCharacter, charJson.partnerCharacter, charJson.freeplayCharacter, charPos);
		}
	}

	function findScript(name:String):Null<String>
	{
		#if sys
		var rel = 'data/characterSelect/characters/$name.hx';
		var p = ModManager.find(rel);
		if (p == null)
			p = 'assets/' + rel;
		if (FileSystem.exists(p))
			return p;
		trace('CharacterSelect: Script nicht gefunden: $rel');
		#else
		var rel = 'data/characterSelect/characters/$name.hx';
		var p = ModManager.find(rel);
		if (p == null)
			p = 'assets/' + rel;
		if (OpenFlAssets.exists(p))
			return p;
		#end
		return null;
	}

	function makeCharacter(scriptName:String):CharacterSelectCharacter
	{
		var path = scriptName != null ? findScript(scriptName) : null;
		var c = new CharacterSelectCharacter(path);
		c.setup();
		return c;
	}

	function addCharacter(name:String, playerScript:String, partnerScript:String, freeplay:String, position:Array<Int>):Void
	{
		characters.set(name, {
			player: makeCharacter(playerScript),
			partner: partnerScript != null ? makeCharacter(partnerScript) : null,
			freeplayCharacter: freeplay,
			position: position,
		});

		characterPositions.set(position[0] + "|" + position[1], name);
	}

	function getCharacterFromPosition(position:Array<Int>):String
	{
		return characterPositions.get(position[0] + "|" + position[1]);
	}

	function makeAtlas(key:String, scroll:Float):FlxAnimate
	{
		try
		{
			var spr = new FlxAnimate(0, 0);
			spr.applyStageMatrix = true;
			spr.antialiasing = true;
			spr.frames = FlxAnimateFrames.fromAnimate(CharacterSelectCharacter.atlasPath(key));
			spr.scrollFactor.set(scroll, scroll);
			return spr;
		}
		catch (e:Dynamic)
		{
			trace('CharacterSelect: Atlas "$key" konnte nicht geladen werden: $e');
			return null;
		}
	}

	function mainSymbolName(key:String):Null<String>
	{
		var path = CharacterSelectCharacter.atlasPath(key) + "/Animation.json";
		var text:String = null;
		#if sys
		if (FileSystem.exists(path))
			text = File.getContent(path);
		#end
		if (text == null && OpenFlAssets.exists(path))
			text = OpenFlAssets.getText(path);
		if (text == null)
			return null;
		if (text.charCodeAt(0) == 0xFEFF)
			text = text.substr(1);
		try
		{
			var j:Dynamic = Json.parse(text);
			return j.AN != null ? j.AN.SN : null;
		}
		catch (e:Dynamic) {}
		return null;
	}

	function playFull(spr:FlxAnimate, key:String, loop:Bool):Void
	{
		try
		{
			if (spr.anim.getByName("full") == null)
			{
				var sn = mainSymbolName(key);
				if (sn == null)
				{
					trace('CharacterSelect: kein Symbolname in der Animation.json von "$key"');
					return;
				}
				spr.anim.addBySymbol("full", sn, 24, loop);
			}

			spr.anim.play("full", true);
		}
		catch (e:Dynamic)
		{
			trace('CharacterSelect: Atlas-Animation konnte nicht starten: $e');
		}
	}

	override function update(elapsed:Float):Void
	{
		if (FlxG.sound.music != null)
			Conductor.songPosition = FlxG.sound.music.time;

		if (!blockingSelection)
		{
			if (controls.UI_UP_P)
			{
				moveSelection(0, -1);
				repeatDelayY = 2;
			}
			else if (controls.UI_DOWN_P)
			{
				moveSelection(0, 1);
				repeatDelayY = 2;
			}
			if (controls.UI_LEFT_P)
			{
				moveSelection(-1, 0);
				repeatDelayX = 2;
			}
			else if (controls.UI_RIGHT_P)
			{
				moveSelection(1, 0);
				repeatDelayX = 2;
			}
		}

		if (controls.ACCEPT && !blockingSelection)
		{
			var cur = characters.get(curCharacter);
			if (cur != null && cur.freeplayCharacter != null)
			{
				if (canAccept)
					acceptCharacter();
			}
			else
			{
				characterGrid.deny(curGridPosition);
				playSfx("characterSelect/deny");
				denyCount++;
				var denyCheck = denyCount;
				new FlxTimer().start(6 / 24, function(t)
				{
					if (denyCheck == denyCount)
						characterGrid.showNormalCursor();
				});
			}
		}

		if (controls.BACK && !blockingSelection && !canReverse)
		{
			curGridPosition = characters.get(persistentCharacter).position.copy();
			changeGridPos([0, 0]);
			changeCharacter(getCharacterFromPosition(curGridPosition));
			characterGrid.select(curGridPosition, true);
			acceptCharacter();
		}
		else if (controls.BACK && canReverse)
		{
			cancelAccept();
		}

		if (canReverse)
			reverseTime += elapsed;

		if (cursorMoveSoundLockout > 0)
			cursorMoveSoundLockout -= elapsed;

		camFollowFinal.setPosition(camFollow.x + camShift.x, camFollow.y + camShift.y);

		super.update(elapsed);
	}

	function moveSelection(dx:Int, dy:Int):Void
	{
		changeGridPos([dx, dy]);
		changeCharacter(getCharacterFromPosition(curGridPosition));
		characterGrid.showNormalCursor();
		characterGrid.select(curGridPosition);
		skipIdleCount = 0;
		playCursorMoveSound();
	}

	override function beatHit():Void
	{
		super.beatHit();

		if (skipIdleCount > 0)
		{
			skipIdleCount--;
		}
		else if (!blockingSelection)
		{
			var cur = characters.get(curCharacter);
			if (cur != null)
			{
				if (cur.player != null)
					cur.player.playIdle();
				if (cur.partner != null)
					cur.partner.playIdle();
			}
		}

		if (speakers != null)
			playFull(speakers, "menu/characterSelect/charSelectSpeakers", false);
	}

	override function stepHit():Void
	{
		if (!blockingSelection)
		{
			var changeAmount = [0, 0];

			if (repeatDelayY > 0)
			{
				repeatDelayY--;
			}
			else
			{
				if (controls.UI_UP)
					changeAmount[1]--;
				if (controls.UI_DOWN)
					changeAmount[1]++;
			}

			if (repeatDelayX > 0)
			{
				repeatDelayX--;
			}
			else
			{
				if (controls.UI_LEFT)
					changeAmount[0]--;
				if (controls.UI_RIGHT)
					changeAmount[0]++;
			}

			if (changeAmount[0] != 0 || changeAmount[1] != 0)
			{
				changeGridPos(changeAmount);
				changeCharacter(getCharacterFromPosition(curGridPosition));
				characterGrid.showNormalCursor();
				characterGrid.select(curGridPosition);
				playCursorMoveSound();
			}
		}

		super.stepHit();
	}

	function acceptCharacter():Void
	{
		blockingSelection = true;
		canReverse = true;

		var cur = characters.get(curCharacter);
		cur.player.playConfirm();
		if (cur.partner != null)
			cur.partner.playConfirm();
		characterGrid.confirm(cur.position);

		playSfx("characterSelect/confirm");

		reverseCount++;
		var reverseCheck = reverseCount;

		FlxG.sound.music.pitch = 1;
		FlxTween.tween(FlxG.sound.music, {pitch: 0.5}, 0.8, {
			ease: FlxEase.quadOut,
			onComplete: function(t)
			{
				if (reverseCheck == reverseCount)
				{
					FlxG.sound.music.fadeOut(0.05);
					finalTimer = new FlxTimer().start(0.3, function(t) leave());
				}
			}
		});
	}

	function cancelAccept():Void
	{
		blockingSelection = false;
		canReverse = false;
		skipIdleCount = 1;
		reverseCount++;

		FlxTween.cancelTweensOf(FlxG.sound.music);
		FlxTween.tween(FlxG.sound.music, {pitch: 1}, reverseTime, {ease: FlxEase.quadIn});

		if (finalTimer != null)
		{
			FlxG.sound.music.fadeIn(0.05, FlxG.sound.music.volume, characterSelectSongVolume);
			finalTimer.cancel();
			finalTimer.destroy();
			finalTimer = null;
		}

		reverseTime = 0;
		characterGrid.showNormalCursor();
		characterGrid.reverseIcon(curGridPosition);

		var cur = characters.get(curCharacter);
		cur.player.playCancel();
		if (cur.partner != null)
			cur.partner.playCancel();
	}

	function leave():Void
	{
		canReverse = false;
		persistentCharacter = curCharacter;
		freeplayCharacter = characters.get(curCharacter).freeplayCharacter;

		FlxG.sound.music.pitch = 1;
		FlxG.sound.music.stop();

		FlxTween.tween(camFollow, {y: camFollow.y - 150}, 0.8, {ease: FlxEase.backIn});
		if (titleBar != null)
			FlxTween.tween(titleBar, {y: titleBar.y + 80}, 0.8, {ease: FlxEase.backIn});
		FlxTween.tween(characterTitle, {y: characterTitle.y + 80}, 0.8, {ease: FlxEase.backIn});
		FlxTween.tween(dipshitBlur, {y: dipshitBlur.y + 220}, 0.8, {ease: FlxEase.backIn});
		FlxTween.tween(dipshitBacking, {y: dipshitBacking.y + 210}, 0.8, {ease: FlxEase.backIn});
		FlxTween.tween(chooseDipshit, {y: chooseDipshit.y + 200}, 0.8, {ease: FlxEase.backIn});
		FlxTween.tween(dipshitDarkBack, {y: dipshitDarkBack.y + 200}, 0.8, {ease: FlxEase.backIn});
		FlxTween.tween(characterGrid, {y: characterGrid.y + 230}, 0.8, {ease: FlxEase.backIn});

		fadeShader.fadeVal = 1;
		FlxTween.tween(fadeShader, {fadeVal: 0}, 0.8, {
			ease: FlxEase.quadIn,
			onComplete: function(t)
			{
				FlxG.switchState(new FreeplayState());
			}
		});
	}

	function startSong():Void
	{
		FlxG.sound.playMusic(Paths.music(characterSelectSong), characterSelectSongVolume);
		Conductor.changeBPM(characterSelectSongBpm);
		Conductor.songPosition = 0;
	}

	function changeCharacter(changeCharacter:String, ?initial:Bool = false):Void
	{
		if (changeCharacter == null)
			changeCharacter = "locked";

		if (changeCharacter == curCharacter)
			return;
		else if (!characters.exists(changeCharacter))
			return;

		var leavingCharacter = curCharacter;
		curCharacter = changeCharacter;

		if (initialPlayerTimer != null)
			initialPlayerTimer.destroy();
		if (initialPartnerTimer != null)
			initialPartnerTimer.destroy();

		var cur = characters.get(curCharacter);

		if (cur.player != null)
		{
			if (initial)
			{
				initialPlayerTimer = new FlxTimer().start(0.2, function(t)
				{
					cur.player.playEnter();
					characterGroup.add(cur.player);
				});
			}
			else
			{
				cur.player.playEnter();
				characterGroup.add(cur.player);
			}
		}
		if (cur.partner != null)
		{
			if (initial)
			{
				initialPartnerTimer = new FlxTimer().start(0.2, function(t)
				{
					cur.partner.playEnter();
					characterGroup.add(cur.partner);
				});
			}
			else
			{
				cur.partner.playEnter();
				characterGroup.add(cur.partner);
			}
		}

		updateCharacterTitle();
		removeList.remove(curCharacter);

		if (characters.exists(leavingCharacter))
		{
			var leaving = characters.get(leavingCharacter);
			leaving.player.playExit();
			if (leaving.partner != null)
				leaving.partner.playExit();

			removeList.push(leavingCharacter);

			new FlxTimer().start(2 / 24, function(t)
			{
				if (removeList.contains(leavingCharacter))
				{
					characterGroup.remove(leaving.player, true);
					if (leaving.partner != null)
						characterGroup.remove(leaving.partner, true);
					removeList.remove(leavingCharacter);
				}
			});
		}
	}

	function updateCharacterTitle():Void
	{
		FlxTween.cancelTweensOf(characterTitle);

		var path = Paths.image("menu/characterSelect/characters/" + curCharacter + "/title");
		if (!assetExists(path))
			path = Paths.image("menu/characterSelect/characters/locked/title");
		characterTitle.loadGraphic(path);

		characterTitle.scale.set(0.75, 0.75);
		characterTitle.updateHitbox();

		characterTitle.setPosition(1280 * 4 / 5, 100);
		characterTitle.x -= characterTitle.width / 2;
		characterTitle.y -= characterTitle.height / 2;
	}

	function changeGridPos(?change:Array<Int>, ?_instant:Bool = false):Void
	{
		if (change == null)
			change = [0, 0];

		curGridPosition[0] += change[0];
		curGridPosition[1] += change[1];

		if (curGridPosition[0] >= gridWidth)
			curGridPosition[0] = 0;
		else if (curGridPosition[0] < 0)
			curGridPosition[0] = gridWidth - 1;

		if (curGridPosition[1] >= gridHeight)
			curGridPosition[1] = 0;
		else if (curGridPosition[1] < 0)
			curGridPosition[1] = gridHeight - 1;

		var targetX = (curGridPosition[0] - 1) * camMoveDistance;
		var targetY = (curGridPosition[1] - 1) * camMoveDistance;

		if (!_instant)
		{
			FlxTween.cancelTweensOf(camShift);
			FlxTween.tween(camShift, {x: targetX, y: targetY}, 3, {ease: FlxEase.quartOut});
		}
		else
		{
			camShift.set(targetX, targetY);
		}
	}

	function playSfx(key:String, volume:Float = 1):Void
	{
		var path = Paths.sound(key);
		if (assetExists(path))
			FlxG.sound.play(path, volume);
	}

	function playCursorMoveSound():Void
	{
		if (cursorMoveSoundLockout > 0)
			return;
		playSfx("characterSelect/select", 0.7);
		cursorMoveSoundLockout = 0.05;
	}
}
