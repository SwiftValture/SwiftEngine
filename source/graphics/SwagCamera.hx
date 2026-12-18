package graphics;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import flixel.math.FlxMatrix;
import openfl.filters.BitmapFilter;

class SwagCamera extends ShaderCamera
{
	var lerpElapsed:Float = 1 / 60;

	public var shakeMatrixFix:Bool = true;
	public var scrollAngle(default, set):Float = 0;

	@:noCompletion var _sinScrollAngle = 0.0;
	@:noCompletion var _cosScrollAngle = 1.0;
	@:noCompletion final __angleMatrix = new FlxMatrix();
	@:noCompletion final __rotatedBounds = new FlxRect();
	@:noCompletion var _fxShakeXOffset:Float = 0;
	@:noCompletion var _fxShakeYOffset:Float = 0;
	@:noCompletion final __lastCanvasMatrix = new FlxMatrix();
	@:noCompletion var __lastCanvasMatrixValid:Bool = false;

	override function set_followLerp(Value:Float):Float
	{
		return followLerp = FlxMath.bound(Value, 0, 1);
	}

	override public function update(elapsed:Float):Void
	{
		lerpElapsed = elapsed;
		super.update(elapsed);
	}

	@:noCompletion inline function __update__trig()
	{
		final radians = mod(scrollAngle, 360) * flixel.math.FlxAngle.TO_RAD;
		_sinScrollAngle = Math.sin(radians);
		_cosScrollAngle = Math.cos(radians);
	}

	public static inline function mod(a:Float, b:Float):Float
	{
		b = Math.abs(b);
		return a - b * Math.floor(a / b);
	}

	function set_scrollAngle(NewAngle:Float):Float
	{
		if (scrollAngle != NewAngle)
		{
			scrollAngle = NewAngle;
			__update__trig();
		}

		return NewAngle;
	}

	@:noCompletion function __get__bounds():FlxRect
	{
		__rotatedBounds.set(viewMarginLeft, viewMarginTop, viewWidth, viewHeight);
		return __get__rotated__bounds();
	}

	@:noCompletion extern inline function __get__rotated__bounds():FlxRect
	{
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

	@:noCompletion var __lastFlashSpriteFilters:Array<BitmapFilter> = [];
	@:noCompletion var __lastFlashSpriteFiltersLength:Int = -1;

	@:noCompletion function __apply__rotated__matrix():Void
	{
		__angleMatrix.identity();
		__angleMatrix.translate(-width * 0.5, -height * 0.5);

		if (shakeMatrixFix)
			__angleMatrix.translate(_fxShakeXOffset, _fxShakeYOffset);

		__angleMatrix.scale(scaleX, scaleY);

		if (!(_sinScrollAngle == 0 && _cosScrollAngle == 1))
			__angleMatrix.rotateWithTrig(_cosScrollAngle, _sinScrollAngle);

		__angleMatrix.translate(width * 0.5, height * 0.5);
		__angleMatrix.scale(FlxG.scaleMode.scale.x, FlxG.scaleMode.scale.y);

		if (!__lastCanvasMatrixValid
			|| __lastCanvasMatrix.a != __angleMatrix.a
			|| __lastCanvasMatrix.b != __angleMatrix.b
			|| __lastCanvasMatrix.c != __angleMatrix.c
			|| __lastCanvasMatrix.d != __angleMatrix.d
			|| __lastCanvasMatrix.tx != __angleMatrix.tx
			|| __lastCanvasMatrix.ty != __angleMatrix.ty)
		{
			canvas.transform.matrix = __angleMatrix;
			__lastCanvasMatrix.copyFrom(__angleMatrix);
			__lastCanvasMatrixValid = true;
		}
	}

	override public function render():Void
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

	override public function updateFollow():Void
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
