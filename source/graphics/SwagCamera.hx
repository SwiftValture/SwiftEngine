package graphics;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.math.FlxMatrix;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import openfl.filters.BitmapFilter;

/**
 * Kamera mit ein paar Performance-Anpassungen.
 *
 * Rotation (scrollAngle), shakeMatrixFix und die dazugehoerigen Hilfsfelder
 * (__angleMatrix, __rotatedBounds, _sin/_cosScrollAngle, ...) stecken im
 * FunkinCrew-flixel-Fork bereits in FlxCamera und werden hier nur benutzt.
 */
class SwagCamera extends ShaderCamera
{
	var lerpElapsed:Float = 1 / 60;

	@:noCompletion final __lastCanvasMatrix = new FlxMatrix();
	@:noCompletion var __lastCanvasMatrixValid:Bool = false;

	@:noCompletion var __lastFlashSpriteFilters:Array<BitmapFilter> = [];
	@:noCompletion var __lastFlashSpriteFiltersLength:Int = -1;

	override public function update(elapsed:Float):Void
	{
		lerpElapsed = elapsed;
		super.update(elapsed);
	}

	/**
	 * Wie im Fork, aber ohne getRotatedBounds, wenn die Kamera nicht rotiert ist.
	 */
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

	/**
	 * Setzt die Canvas-Matrix nur, wenn sie sich wirklich geaendert hat.
	 * Die Matrix selbst kommt aus dem Fork (__get__rotated__matrix).
	 */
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

	override function updateFollow():Void
	{
		if (deadzone == null)
		{
			target.getMidpoint(_point);
			_point.addPoint(targetOffset);

			_scrollTarget.set(_point.x - width * 0.5, _point.y - height * 0.5);
		}
		else
		{
			var edge:Float;
			var targetX:Float = target.x + targetOffset.x;
			var targetY:Float = target.y + targetOffset.y;

			if (style == SCREEN_BY_SCREEN)
			{
				if (targetX >= viewRight)
					_scrollTarget.x += viewWidth;
				else if (targetX + target.width < viewLeft)
					_scrollTarget.x -= viewWidth;

				if (targetY >= viewBottom)
					_scrollTarget.y += viewHeight;
				else if (targetY + target.height < viewTop)
					_scrollTarget.y -= viewHeight;

				bindScrollPos(_scrollTarget);
			}
			else
			{
				edge = targetX - deadzone.x;

				if (_scrollTarget.x > edge)
					_scrollTarget.x = edge;

				edge = targetX + target.width - deadzone.x - deadzone.width;

				if (_scrollTarget.x < edge)
					_scrollTarget.x = edge;

				edge = targetY - deadzone.y;

				if (_scrollTarget.y > edge)
					_scrollTarget.y = edge;

				edge = targetY + target.height - deadzone.y - deadzone.height;

				if (_scrollTarget.y < edge)
					_scrollTarget.y = edge;
			}

			if ((target is FlxSprite))
			{
				if (_lastTargetPosition == null)
					_lastTargetPosition = FlxPoint.get(target.x, target.y);

				_scrollTarget.x += (target.x - _lastTargetPosition.x) * followLead.x;
				_scrollTarget.y += (target.y - _lastTargetPosition.y) * followLead.y;

				_lastTargetPosition.x = target.x;
				_lastTargetPosition.y = target.y;
			}
		}

		if (followLerp >= 1.0)
		{
			scroll.copyFrom(_scrollTarget);
		}
		else if (followLerp > 0.0)
		{
			final adjustedLerp:Float = 1.0 - Math.pow(1.0 - followLerp, lerpElapsed * 60);

			scroll.add((_scrollTarget.x - scroll.x) * adjustedLerp, (_scrollTarget.y - scroll.y) * adjustedLerp);
		}
	}
}
