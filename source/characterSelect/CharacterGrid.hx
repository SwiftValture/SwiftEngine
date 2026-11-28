package characterSelect;

import characterSelect.CharacterSelectState.CharacterSelectGroup;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.math.FlxPoint;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import shaderslmfao.HueShader;

class CharacterGrid extends FlxSpriteGroup
{
	var grid:Array<Array<FlxSprite>> = [[]];
	var gridArea:Int;

	var cursor:FlxSprite;
	var cursorBack:FlxSprite;
	var cursorFarBack:FlxSprite;

	var cursorPos:FlxPoint = new FlxPoint();
	var cursorBackPos:FlxPoint = new FlxPoint();
	var cursorFarBackPos:FlxPoint = new FlxPoint();

	var cursorConfrim:FlxSprite;
	var cursorDeny:FlxSprite;

	public var forceTrackPosition:Array<Int> = null;

	public function new(_x:Float = 0, _y:Float = 0, _width:Int, _height:Int, _characterMap:Map<String, CharacterSelectGroup>)
	{
		super(_x, _y);

		gridArea = _width * _height;

		var iconGrid:Array<Array<String>> = [];
		for (i in 0..._width)
		{
			var column:Array<String> = [];
			for (j in 0..._height)
			{
				var found:Bool = false;
				for (key => val in _characterMap)
				{
					if (val.position[0] == i && val.position[1] == j)
					{
						if (CharacterSelectState.assetExists(Paths.image('menu/characterSelect/characters/' + key + '/icon')))
						{
							column.push(key);
							found = true;
						}
						break;
					}
				}
				if (!found)
					column.push('');
			}
			iconGrid.push(column);
		}

		cursorFarBack = new FlxSprite().loadGraphic(Paths.image('menu/characterSelect/charSelector'));
		cursorFarBack.color = 0xFF3C74F7;
		cursorFarBack.blend = ADD;
		add(cursorFarBack);

		cursorBack = new FlxSprite().loadGraphic(Paths.image('menu/characterSelect/charSelector'));
		cursorBack.color = 0xFF3EBBFF;
		cursorBack.blend = ADD;
		add(cursorBack);

		cursor = new FlxSprite().loadGraphic(Paths.image('menu/characterSelect/charSelector'));
		add(cursor);
		FlxTween.color(cursor, 0.2, 0xFFFFFF00, 0xFFFFCF00, {type: PINGPONG});

		cursorConfrim = new FlxSprite();
		cursorConfrim.frames = Paths.getSparrowAtlas('menu/characterSelect/charSelectorConfirm');
		cursorConfrim.animation.addByPrefix('shake', '', 24, false);
		cursorConfrim.visible = false;
		add(cursorConfrim);

		cursorDeny = new FlxSprite();
		cursorDeny.frames = Paths.getSparrowAtlas('menu/characterSelect/charSelectorDenied');
		cursorDeny.animation.addByPrefix('shake', '', 24, false);
		cursorDeny.visible = false;
		add(cursorDeny);

		var idCount = 0;

		for (gx in 0...iconGrid.length)
		{
			for (gy in 0...iconGrid[gx].length)
			{
				var icon:FlxSprite;
				if (iconGrid[gx][gy] != '')
				{
					icon = new FlxSprite(40, 40);
					icon.frames = Paths.getSparrowAtlas('menu/characterSelect/characters/' + iconGrid[gx][gy] + '/icon');
					icon.animation.addByPrefix('hold', '', 0, false);
					icon.animation.addByPrefix('play', '', 24, false);
					icon.animation.play('hold');
					icon.x -= icon.width / 2;
					icon.y -= icon.height / 2;
					icon.ID = idCount;
				}
				else
				{
					icon = new FlxSprite(40, 40).loadGraphic(Paths.image('menu/characterSelect/lock'));
					icon.x -= icon.width / 2;
					icon.y -= icon.height / 2;
					var lockShader = new HueShader((15 * gx) + (30 * gy));
					icon.shader = lockShader.shader;
					icon.ID = idCount + gridArea;
				}
				icon.x += 100 * gx;
				icon.y += 100 * gy;

				grid[gx].push(icon);
				add(icon);
				idCount++;
			}
			grid.push([]);
		}
	}

	override function update(elapsed:Float):Void
	{
		if (forceTrackPosition != null)
			select(forceTrackPosition, true);

		cursor.setPosition(cursorPos.x + x, cursorPos.y + y);
		cursorBack.setPosition(cursorBackPos.x + x, cursorBackPos.y + y);
		cursorFarBack.setPosition(cursorFarBackPos.x + x, cursorFarBackPos.y + y);

		super.update(elapsed);
	}

	public function select(pos:Array<Int>, ?instant:Bool = false):Void
	{
		for (gx in 0...grid.length)
		{
			for (gy in 0...grid[gx].length)
			{
				var spr = grid[gx][gy];
				FlxTween.cancelTweensOf(spr.scale);

				if (gx == pos[0] && gy == pos[1])
				{
					FlxTween.tween(spr.scale, {x: 1, y: 1}, 0.4, {ease: FlxEase.expoOut});

					FlxTween.cancelTweensOf(cursorPos);
					FlxTween.cancelTweensOf(cursorBackPos);
					FlxTween.cancelTweensOf(cursorFarBackPos);

					var cx = 40 + (100 * gx);
					var cy = 40 + (100 * gy);

					if (!instant)
					{
						FlxTween.tween(cursorPos, {x: cx - cursor.width / 2, y: cy - cursor.height / 2}, 0.25, {ease: FlxEase.expoOut});
						FlxTween.tween(cursorBackPos, {x: cx - cursorBack.width / 2, y: cy - cursorBack.height / 2}, 0.5, {ease: FlxEase.expoOut});
						FlxTween.tween(cursorFarBackPos, {x: cx - cursorFarBack.width / 2, y: cy - cursorFarBack.height / 2}, 0.75, {ease: FlxEase.expoOut});
					}
					else
					{
						cursorPos.set(cx - cursor.width / 2, cy - cursor.height / 2);
						cursorBackPos.set(cx - cursorBack.width / 2, cy - cursorBack.height / 2);
						cursorFarBackPos.set(cx - cursorFarBack.width / 2, cy - cursorFarBack.height / 2);
					}
				}
				else
				{
					FlxTween.tween(spr.scale, {x: 0.83, y: 0.83}, 0.4, {ease: FlxEase.expoOut});
				}
			}
		}
	}

	function placeOverlay(overlay:FlxSprite, pos:Array<Int>):Void
	{
		var mid = grid[pos[0]][pos[1]].getMidpoint();
		overlay.animation.play('shake', true);
		overlay.visible = true;
		overlay.setPosition(mid.x - overlay.width / 2, mid.y - overlay.height / 2);
		mid.put();

		cursor.visible = false;
		cursorBack.visible = false;
		cursorFarBack.visible = false;
		select(pos, true);
	}

	public function confirm(pos:Array<Int>):Void
	{
		placeOverlay(cursorConfrim, pos);
		if (grid[pos[0]][pos[1]].ID < gridArea)
			grid[pos[0]][pos[1]].animation.play('play', true);
	}

	public function deny(pos:Array<Int>):Void
	{
		placeOverlay(cursorDeny, pos);
	}

	public function showNormalCursor():Void
	{
		cursorConfrim.visible = false;
		cursorDeny.visible = false;
		cursor.visible = true;
		cursorBack.visible = true;
		cursorFarBack.visible = true;
	}

	public function reverseIcon(pos:Array<Int>):Void
	{
		if (grid[pos[0]][pos[1]].ID < gridArea)
			grid[pos[0]][pos[1]].animation.play('play', true, true);
	}
}
