package;

import flixel.FlxGame;
import flixel.math.FlxRandom;
import openfl.display.Sprite;

class Main extends Sprite
{

	public function new()
	{
		super();

		addChild(new FlxGame(640, 720, MenuState, true));
	}
}
