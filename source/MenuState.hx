import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.ui.FlxButton;
import flixel.util.FlxColor;
import flixel.util.FlxSave;
import openfl.system.System;

class MenuState extends FlxState {

    var playButton:FlxButton;
    var quitButton:FlxButton;
    var scoreText:FlxText;

    override function create() {

        super.create();

        var gameTitle:FlxText = new FlxText(FlxG.width / 2 - 130, FlxG.height / 2 - 300, 0, "Space Shooter", 30);
        var PS:PlayState = new PlayState();


        playButton = new FlxButton(FlxG.width / 2 - 50, FlxG.height / 2 - 150, "Play", function(){
            FlxG.switchState(PlayState.new);
        });

  
        scoreText = new FlxText(FlxG.width / 2 - 120, FlxG.height / 2 + 50, 0, "High Score " + PlayState.highScore, 30);
        scoreText.color = FlxColor.ORANGE;

        quitButton = new FlxButton(FlxG.width / 2 - 50, FlxG.height / 2 - 50, "Quit", function() {
           System.exit(0);
        });

        playButton.scale.set(2, 2);
        playButton.label.scale.set(2, 2);
        playButton.label.color = FlxColor.GREEN;

        quitButton.label.scale.set(2, 2);
        quitButton.scale.set(2, 2);
        quitButton.label.color = FlxColor.RED;


        add(gameTitle);
        add(playButton);
        add(scoreText);
        add(quitButton);

    }

    override function update(elapsed:Float) {
        super.update(elapsed);
    }

}
