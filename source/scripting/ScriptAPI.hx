package scripting;

import animate.FlxAnimate;
import animate.FlxAnimateFrames;
import flixel.FlxBasic;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.addons.display.FlxBackdrop;
import flixel.addons.display.FlxTiledSprite;
import flixel.addons.effects.FlxTrail;
import flixel.group.FlxGroup;
import flixel.group.FlxSpriteGroup;
import flixel.math.FlxMath;
import flixel.math.FlxPoint;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import flixel.util.FlxGradient;
import flixel.util.FlxTimer;
import openfl.display.BlendMode;
import openfl.filters.ShaderFilter;
import shaderslmfao.AdjustColorShader;
import shaderslmfao.BuildingShaders;
import shaderslmfao.FishEyeShader;
import shaderslmfao.GausianBlur;
import shaderslmfao.MissMeShader;
import shaderslmfao.PixelPerfect;
import shaderslmfao.PixelPerfectShader;
import shaderslmfao.RainShader;
import shaderslmfao.Vinegar;
import shaderslmfao.WarpShader;
import ui.PreferencesMenu;
import stages.BGSprite;
import stages.BackgroundDancer;
import stages.BackgroundGirls;
import characters.Boyfriend;
import characters.Character;
import song.Conductor;
import backend.CoolUtil;
import shaderslmfao.CustomShader;
import cutscenes.DialogueBox;
import states.PlayState;
import graphics.ShaderCamera;
import song.Song;
import graphics.SwagCamera;
import shaderslmfao.WiggleEffect;
#if (VIDEOS_ALLOWED && !html5)
import hxcodec.VideoSprite;
#end

class ScriptAPI
{
	public static function expose(set:String->Dynamic->Void, state:FlxState):Void
	{
		set('state', state);
		set('add', function(o:FlxBasic):FlxBasic
		{
			state.add(o);
			return o;
		});
		set('remove', function(o:FlxBasic):FlxBasic
		{
			state.remove(o, true);
			return o;
		});
		set('insertBefore', function(reference:FlxBasic, object:FlxBasic):FlxBasic
		{
			var index = state.members.indexOf(reference);
			if (index == -1)
				state.add(object);
			else
				state.insert(index, object);
			return object;
		});
		set('insertAfter', function(reference:FlxBasic, object:FlxBasic):FlxBasic
		{
			var index = state.members.indexOf(reference);
			if (index == -1)
				state.add(object);
			else
				state.insert(index + 1, object);
			return object;
		});

		set('Std', ScriptStd);
		set('Math', Math);
		set('Reflect', Reflect);
		set('fpsLerp', CoolUtil.fpsLerp);
		set('CoolUtil', CoolUtil);
		set('Paths', Paths);
		set('Conductor', Conductor);
		set('Song', Song);
		set('PlayState', PlayState);
		set('PreferencesMenu', PreferencesMenu);
		set('daPixelZoom', PlayState.daPixelZoom);
		set('VIDEOS_ALLOWED', #if (VIDEOS_ALLOWED && !html5) true #else false #end);
		set('FlxG', FlxG);
		set('FlxSprite', FlxSprite);
		set('FlxText', FlxText);
		set('FlxGroup', FlxGroup);
		set('FlxSpriteGroup', FlxSpriteGroup);
		set('FlxTypedGroup', FlxTypedGroup);
		set('FlxAnimate', FlxAnimate);
		set('FlxAnimateFrames', FlxAnimateFrames);
		set('FlxSound', FlxSound);
		set('FlxTrail', FlxTrail);
		set('FlxTiledSprite', FlxTiledSprite);
		set('FlxBackdrop', FlxBackdrop);
		set('FlxTween', FlxTween);
		set('FlxTimer', FlxTimer);
		set('FlxMath', FlxMath);
		set('FlxPoint', {get: FlxPoint.get});
		set('FlxGradient', FlxGradient);
		set('FlxCamera', ShaderCamera);
		set('SwagCamera', SwagCamera);
		set('BGSprite', BGSprite);
		set('Character', Character);
		set('Boyfriend', Boyfriend);
		set('DialogueBox', DialogueBox);
		set('BackgroundDancer', BackgroundDancer);
		set('BackgroundGirls', BackgroundGirls);
		set('Shader', CustomShader);
		set('CustomShader', CustomShader);
		set('WiggleEffect', WiggleEffect);
		set('WiggleEffectType', WiggleEffectType);
		set('ShaderFilter', ShaderFilter);
		set('AdjustColorShader', AdjustColorShader);
		set('FishEyeShader', FishEyeShader);
		set('PixelPerfectShader', PixelPerfectShader);
		set('PixelPerfect', PixelPerfect);
		set('BuildingShaders', BuildingShaders);
		set('RainShader', RainShader);
		set('MissMeShader', MissMeShader);
		set('Vinegar', Vinegar);
		set('GausianBlur', GausianBlur);
		set('WarpShader', WarpShader);
		#if (VIDEOS_ALLOWED && !html5)
		set('VideoSprite', VideoSprite);
		#end
		set('BlendMode', {
			ADD: BlendMode.ADD,
			MULTIPLY: BlendMode.MULTIPLY,
			SCREEN: BlendMode.SCREEN,
			NORMAL: BlendMode.NORMAL
		});
		set('FlxAxes', {X: FlxAxes.X, Y: FlxAxes.Y, XY: FlxAxes.XY});
		set('FlxColor', {
			WHITE: 0xFFFFFFFF,
			BLACK: 0xFF000000,
			RED: 0xFFFF0000,
			GRAY: 0xFF808080,
			TRANSPARENT: 0x00000000,
			fromRGB: function(r:Int, g:Int, b:Int, a:Int = 255):Int return FlxColor.fromRGB(r, g, b, a)
		});
		set('FlxEase', {
			cubeIn: FlxEase.cubeIn,
			cubeOut: FlxEase.cubeOut,
			cubeInOut: FlxEase.cubeInOut,
			quadIn: FlxEase.quadIn,
			quadOut: FlxEase.quadOut,
			quadInOut: FlxEase.quadInOut,
			sineIn: FlxEase.sineIn,
			sineOut: FlxEase.sineOut,
			sineInOut: FlxEase.sineInOut,
			linear: FlxEase.linear
		});
	}
}
