import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.ui.FlxButton;
import flixel.util.FlxColor;

class GameOverState extends FlxState {
    
    var replayButton:FlxButton;
    var menuButton:FlxButton;

    override function create() {

        var gameOverText:FlxText = new FlxText(FlxG.width / 2 - 130, FlxG.height / 2 - 300, 0, "Game Over", 30);

        super.create();
         
        replayButton =  new FlxButton(FlxG.width / 2 - 50, FlxG.height / 2 - 150, "Play Again", function(){
            FlxG.switchState(PlayState.new);
        });

        menuButton =  new FlxButton(FlxG.width / 2 - 50, FlxG.height / 2 - 50, "Go To Menu", function(){
            FlxG.switchState(MenuState.new);
        });

        replayButton.scale.set(2, 2);
        replayButton.label.scale.set(2, 2);
        replayButton.label.color = FlxColor.GREEN;

        menuButton.label.scale.set(2, 2);
        menuButton.scale.set(2, 2);
        menuButton.label.color = FlxColor.BLUE;

        add(gameOverText);
        add(replayButton);
        add(menuButton);

    }

}