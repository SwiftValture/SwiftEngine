function stepHit(curStep)
{
	switch (curStep)
	{
		case 0:
			// Camera Movement | time: 0.965517 | params: [0]
			// Camera Modulo Change | time: 44 | params: [1,0.5]

		case 64:
			// Camera Movement | time: 5647.058824 | params: [1]

		case 80:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 96:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});

		case 112:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 120:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.1);
				}
			});

		case 128:
			// Camera Movement | time: 11294.058824 | params: [0]
			// Camera Modulo Change | time: 11337.093306 | params: [1,0.7]

		case 130:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});

		case 192:
			// Camera Movement | time: 16941.058824 | params: [1]
			// Camera Modulo Change | time: 16984.093306 | params: [1,0.9]

		case 208:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 224:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.1);
				}
			});

		case 232:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 240:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});

		case 254:
			// Camera Modulo Change | time: 22454.093306 | params: [1,1.5]

		case 256:
			// Camera Movement | time: 22588.058824 | params: [0]

		case 268:
			// Camera Position | time: 23646.093306 | params: [320,-10,null,null,null,null,true]
			// Camera Movement | time: 23646.093306 | params: [0]

			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 0.95}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 0.95);
				}
			});

		case 288:
			// Camera Movement | time: 25411.058824 | params: [1]

			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});

		case 302:
			// Camera Modulo Change | time: 26646.093306 | params: [1,0]

		case 312:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 316:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.1);
				}
			});

		case 319:
			// Camera Modulo Change | time: 28146.093306 | params: [1,1.5]

		case 320:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});
		// Camera Movement | time: 28279.058824 | params: [0]

		case 352:
			// Camera Position | time: 31057.093306 | params: [320,-10,null,null,null,null,true]
			// Camera Movement | time: 31057.093306 | params: [0]

			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 0.95}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 0.95);
				}
			});

		case 367:
			// Camera Modulo Change | time: 32381.093306 | params: [1,0]

		case 368:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});

		case 383:
			// Camera Modulo Change | time: 33793.093306 | params: [1,0.5]

		case 384:
			// Camera Movement | time: 33881.387424 | params: [1]

			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 400:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.1);
				}
			});

		case 416:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 432:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.1);
				}
			});

		case 444:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 447:
			// Camera Modulo Change | time: 39440.093306 | params: [1,1.7]

		case 448:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});

		case 464:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.04}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.04);
				}
			});

		case 472:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.08}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.08);
				}
			});

		case 480:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.12}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.12);
				}
			});

		case 488:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.16}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.16);
				}
			});

		case 496:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.2}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.2);
				}
			});

		case 504:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.1);
				}
			});

		case 511:
			// Camera Modulo Change | time: 45087.093306 | params: [2,1.8]

		case 512:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});
		// Camera Movement | time: 45176.058824 | params: [0]

		case 532:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 540:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});

		case 576:
			// Camera Movement | time: 50823.058824 | params: [1]

		case 596:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 600:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.1);
				}
			});

		case 604:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});

		case 620:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 640:
			// Camera Position | time: 56469.093306 | params: [320,-10,null,null,null,null,true]
			// Camera Movement | time: 56469.093306 | params: [0]

			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 0.95}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 0.95);
				}
			});

		case 651:
			// Camera Modulo Change | time: 57440.093306 | params: [2,1.9]

		case 656:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});

		case 672:
			// Camera Movement | time: 59294.058824 | params: [1]

		case 688:
			// Camera Position | time: 60704.093306 | params: [320,-10,null,null,null,null,true]
			// Camera Movement | time: 60704.093306 | params: [0]

			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 0.95}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 0.95);
				}
			});

		case 704:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});
		// Camera Movement | time: 62117.058824 | params: [1]

		case 720:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 736:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.1);
				}
			});

		case 752:
			// Camera Position | time: 66351.093306 | params: [320,-10,null,null,null,null,true]
			// Camera Movement | time: 66351.093306 | params: [0]

			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 0.95}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 0.95);
				}
			});

		case 767:
			// Camera Modulo Change | time: 67675.093306 | params: [4,0.5]

		case 768:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});
		// Camera Movement | time: 67764.058824 | params: [0]

		case 828:
			// Camera Movement | time: 73057.858012 | params: [1]

		case 864:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.05}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.05);
				}
			});

		case 888:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1.1}, Conductor.stepCrochet / 1000 * 32, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1.1);
				}
			});

		case 895:
			// Camera Modulo Change | time: 78969.093306 | params: [1,0.7]

		case 896:
			FlxTween.cancelTweensOf(cameraZoomTarget);

			FlxTween.tween(cameraZoomTarget, {zoom: defaultCamZoom * 1}, Conductor.stepCrochet / 1000 * 120, {
				ease: FlxEase.expoOut,
				onComplete: function(tween)
				{
					setDefaultCamZoom(defaultCamZoom * 1);
				}
			});
	}
}
