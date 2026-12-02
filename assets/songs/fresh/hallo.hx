function beatHit(curBeat)
{
	switch (curBeat)
	{
		case 16:
			setCamZooming(true);
			setGfSpeed(2);
		case 48:
			setGfSpeed(1);
		case 80:
			setGfSpeed(2);
		case 112:
			setGfSpeed(1);
	}
}
