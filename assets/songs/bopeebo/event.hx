function beatHit(curBeat)
{
	if (curBeat % 8 == 7)
	{
		boyfriend.playAnim('hey', true);
	}

	switch (curBeat)
	{
		case 128, 129, 130:
			vocals.volume = 0;
	}
}
