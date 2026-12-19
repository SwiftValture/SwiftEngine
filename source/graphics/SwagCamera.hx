package graphics;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.math.FlxMatrix;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import openfl.filters.BitmapFilter;

class SwagCamera extends ShaderCamera
{
	@:noCompletion final __lastCanvasMatrix = new FlxMatrix();
	@:noCompletion var __lastCanvasMatrixValid:Bool = false;

	@:noCompletion var __lastFlashSpriteFilters:Array<BitmapFilter> = [];
	@:noCompletion var __lastFlashSpriteFiltersLength:Int = -1;

	@:noCompletion override function __get__bounds():FlxRect
	{
		__rotatedBounds.set(viewMarginLeft, viewMarginTop, viewWidth, viewHeight);

		if (_sinScrollAngle == 0 && _cosScrollAngle == 1)
			return __rotatedBounds;

		return __rotatedBounds.getRotatedBounds(scrollAngle, FlxPoint.weak(__rotatedBounds.width * 0.5, __rotatedBounds.height * 0.5), __rotatedBounds);
	}

	@:noCompletion function __applyFlashSpriteFilters():Void
	{
		final targetFilters = filtersEnabled ? filters : null;

		if (!__flashSpriteFiltersChanged(targetFilters))
			return;

		flashSprite.filters = targetFilters;
	}

	@:noCompletion function __flashSpriteFiltersChanged(value:Null<Array<BitmapFilter>>):Bool
	{
		final length = value == null ? -1 : value.length;

		if (__lastFlashSpriteFiltersLength == length)
		{
			var i = length;

			while (i-- > 0)
			{
				if (__lastFlashSpriteFilters[i] != value[i])
					break;
			}

			if (i < 0)
				return false;
		}

		__lastFlashSpriteFiltersLength = length;
		__lastFlashSpriteFilters.resize(length < 0 ? 0 : length);

		for (i in 0...__lastFlashSpriteFilters.length)
			__lastFlashSpriteFilters[i] = value[i];

		return true;
	}

	@:noCompletion function __apply__rotated__matrix():Void
	{
		final m = __get__rotated__matrix();

		if (!__lastCanvasMatrixValid
			|| __lastCanvasMatrix.a != m.a
			|| __lastCanvasMatrix.b != m.b
			|| __lastCanvasMatrix.c != m.c
			|| __lastCanvasMatrix.d != m.d
			|| __lastCanvasMatrix.tx != m.tx
			|| __lastCanvasMatrix.ty != m.ty)
		{
			canvas.transform.matrix = m;
			__lastCanvasMatrix.copyFrom(m);
			__lastCanvasMatrixValid = true;
		}
	}

	override function render():Void
	{
		__applyFlashSpriteFilters();

		if (FlxG.renderTile)
			__apply__rotated__matrix();

		var currItem = _headOfDrawStack;

		while (currItem != null)
		{
			currItem.render(this);
			currItem = currItem.next;
		}
	}
}
