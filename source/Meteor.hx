import flixel.FlxSprite;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import flixel.util.FlxSave;

class Meteor extends FlxSprite {

	public function new() {
		super();

		loadGraphic(AssetPaths.meteor__png, false, 101, 84);
		scale.set(Random.float(0.47, 1.3), Random.float(0.47, 1.3));
	}

}
