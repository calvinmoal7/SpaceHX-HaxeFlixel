package;

import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.addons.editors.tiled.TiledImageLayer;
import flixel.addons.editors.tiled.TiledImageTile;
import flixel.addons.editors.tiled.TiledLayer.TiledLayerType;
import flixel.addons.editors.tiled.TiledMap;
import flixel.addons.editors.tiled.TiledObject;
import flixel.addons.editors.tiled.TiledObjectLayer;
import flixel.addons.editors.tiled.TiledTileLayer;
import flixel.addons.editors.tiled.TiledTilePropertySet;
import flixel.addons.editors.tiled.TiledTileSet;
import flixel.addons.tile.FlxTileSpecial;
import flixel.addons.tile.FlxTilemapExt;
import flixel.group.FlxGroup;
import flixel.math.FlxRandom;
import flixel.math.FlxVelocity;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import flixel.tile.FlxTilemap;
import flixel.ui.FlxBar;
import flixel.util.FlxColor;
import flixel.util.FlxSave;
import flixel.util.FlxSpriteUtil;
import flixel.util.FlxTimer;
import haxe.io.Path;

class PlayState extends FlxState
{

	var player:FlxSprite;
	final playerSpeed = 250;

	var star:FlxSprite;
	var stars:FlxTypedGroup<FlxSprite>;
	
	var meteorGroup:FlxTypedGroup<FlxSprite>;
	var meteor:Meteor;
	var mSpeed = 110;


	var lazerGroup:FlxTypedGroup<FlxSprite>;
	var leftLazer:FlxSprite;
	var rightLazer:FlxSprite;

	var timer:FlxTimer;
	var speedTimer:FlxTimer;

	var healthBar:FlxBar;
	var healthAmount:FlxText;

	var shield:FlxSprite;
	var shieldBar:FlxBar;
	var shieldAmount:FlxText;
	var shieldPowerupSprite:FlxSprite;
	var shieldPowerupGroup:FlxTypedGroup<FlxSprite>;
	var shieldPowerupChance:Int;
	
	var canShoot = true;

	var stopped = false;

	var selectedWeapon:String = "laser";
	
	var ht:Float;
	var stext:Float;

	public static var highScore:Int = 0;
	public var tempHighScore:Int = 0;
	public var highScoreText:FlxText;

	var shootSound:FlxSound;
	var damageSound:FlxSound;
	var explosion:FlxSound;

	override public function create()
	{

		super.create();

		var music:FlxSound = new FlxSound();
		music.loadStream(AssetPaths.game_music__wav, true);
		music.volume = 0.01;
		music.play();

		shootSound = new FlxSound();
		shootSound.loadStream(AssetPaths.laser__wav, false);
		shootSound.volume = 0.01;

		damageSound = new FlxSound();
		damageSound.loadStream(AssetPaths.damage__ogg, false);
		damageSound.volume = 0.05;

		explosion = new FlxSound();
		explosion.loadStream(AssetPaths.explosion__wav, false);
		explosion.volume = 0.008;

		
		player = new FlxSprite(300, 620);
		player.immovable = true;

		player.loadGraphic(AssetPaths.player__png, true, 112, 75);
		
		stars = new FlxTypedGroup<FlxSprite>();
		
		meteorGroup = new FlxTypedGroup<FlxSprite>();

		shieldPowerupSprite = new FlxSprite();

		shieldPowerupSprite.makeGraphic(15, 15, FlxColor.CYAN);

		shieldPowerupGroup = new FlxTypedGroup<FlxSprite>();

		shield = new FlxSprite();
		shield.loadGraphic(AssetPaths.spr_shield__png, false, 556, 556);
		shield.scale.x = 0.3;
		shield.scale.y = 0.3;
		shield.updateHitbox();

		lazerGroup = new FlxTypedGroup<FlxSprite>();


		for(i in 0...14){
			stars.add(new FlxSprite(Random.int(0, FlxG.width), Random.int(0, FlxG.height), AssetPaths.star__png));
		}

		for(star in stars){
			star.scale.set(0.2, 0.2);
		}
	
		timer = new FlxTimer();
		speedTimer = new FlxTimer();

		timer.start(2.5, function(_) {
			for(i in 0...20){
				meteor = new Meteor();
				meteor.setPosition(Random.int(0, FlxG.width), Random.int(-450, 0));
				meteorGroup.add(meteor);
			}
			
		}, 0);


		speedTimer.start(10, function(_) {		
			mSpeed += 10;
		}, 0);

		healthBar = new FlxBar(40, 50, LEFT_TO_RIGHT, 200, 30, null,  null, 0, 100, true);
		healthBar.createFilledBar(FlxColor.BLACK, FlxColor.fromRGB(10, 223, 40), true, FlxColor.fromRGB(10, 223, 40)); 
		healthBar.percent = 100;
		
		ht = healthBar.percent;

		healthAmount = new FlxText(healthBar.x + 70, healthBar.y + 2, ht + "%", 20);
		healthAmount.color = FlxColor.WHITE;


		shieldBar = new FlxBar(40, 100, LEFT_TO_RIGHT, 200, 30, null,  null, 0, 100, true);
		shieldBar.createFilledBar(FlxColor.BLACK, FlxColor.CYAN, true, FlxColor.CYAN); 
		shieldBar.percent = 100; 

		stext = shieldBar.percent;

		shieldAmount = new FlxText(shieldBar.x + 70, shieldBar.y + 2, stext + "%", 20);
		shieldAmount.color = FlxColor.WHITE;

		highScoreText = new FlxText(healthBar.x + 400, healthBar.y + 2, 0, "High Score" + ' $tempHighScore', 20);
		highScoreText.color = FlxColor.ORANGE;

		add(lazerGroup);
		add(stars);
		add(player);
		add(meteorGroup);
		add(shield);
		add(shieldBar);
		add(shieldAmount);
		add(highScoreText);
		add(shieldPowerupGroup);
		add(healthBar);
		add(healthAmount);
		add(music);
		add(shootSound);

	}

	override public function update(elapsed:Float)
	{

		moveObjects();
		playerMovement();
		shootWeapon();


		// FlxSpriteUtil.drawCircle(player, -1, -1, 60, FlxColor.CYAN);

		super.update(elapsed);
	}

	private function moveObjects(){

		for(star in stars){
			star.velocity.y = 150;
			if(star.y > FlxG.height){
				star.y = -5;
				star.x = Random.int(0, FlxG.width);
			}
		}

		for(meteor in meteorGroup){
			meteor.velocity.y = mSpeed;
			if(meteor.y > FlxG.height){
				meteorGroup.remove(meteor);
			}

			if(FlxG.collide(meteor, player)){

				damageSound.play();

				if(stext > 0){
					shieldBar.percent -= 10;
					meteorGroup.remove(meteor);
					stext -= 10;
					shieldAmount.text = stext + "%";
				}

				if(stext == 0){
					shield.visible = false;
					healthBar.percent -= 10;
					meteorGroup.remove(meteor);
					ht -= 10;
					healthAmount.text = ht + "%";
				}

			}

			for(pickup in shieldPowerupGroup){
				pickup.velocity.y = mSpeed;

				if(pickup.y > FlxG.height){
					shieldPowerupGroup.remove(pickup);

				}

				if(FlxG.collide(pickup, player)){
					if (stext < 100){
						stext += 10;
					}
					
					
					if(shieldBar.percent < 100){
						shieldBar.percent += 10;
					}
					shieldAmount.text = stext + "%";
					shieldPowerupGroup.remove(pickup);
					if(stext > 100){
						stext = 100;
					}
					if(stext < 0){
						stext = 0;
					}
					
					if(shieldBar.percent > 0){
						shield.visible = true;
					}
				}

			}

		}


		shield.setPosition(player.x - 30, player.y - 40);
		shield.velocity.set(player.velocity.x, player.velocity.y);

		
	}

	private function playerMovement() {

		player.velocity.x = 0;

		if(FlxG.keys.pressed.D){
			player.velocity.x = playerSpeed;
		}
		if(FlxG.keys.pressed.A){
			player.velocity.x = -playerSpeed;
		}

		if(player.x < 0){
			player.x = 0;
		}
		if(player.x > FlxG.width - player.width){
			player.x = FlxG.width - player.width;
		}

		
		if(healthBar.percent == 0){
			FlxG.switchState(GameOverState.new);
			tempHighScore = 0;
		}

	}

	private function shootLazer() {
		
		if(FlxG.keys.justPressed.SPACE){
			shootSound.play();
			lazerGroup.add(new FlxSprite(player.x + player.width / 2, player.y + player.height / 2, AssetPaths.laser__png));
		}
			
		for(lazer in lazerGroup){
			lazer.velocity.y = -300;
			for(meteor in meteorGroup){
				if(FlxG.collide(lazer, meteor)){

					shieldPowerupChance = Random.int(1, 100);
					
					switch(shieldPowerupChance){
						case 1, 2, 3, 4, 5, 6, 7, 8, 9, 10: {
							shieldPowerupSprite = new FlxSprite();
							shieldPowerupSprite.makeGraphic(15, 15, FlxColor.CYAN);
					shieldPowerupSprite.setPosition(meteor.x + 20, meteor.y + 20);
					shieldPowerupGroup.add(shieldPowerupSprite);
						};
					}

					

					tempHighScore += 20;
					if(tempHighScore > highScore){
						highScore = tempHighScore;
					}
					
					highScoreText.text = "High Score" + tempHighScore;

					lazerGroup.remove(lazer);
					explosion.play();
					meteor.kill();
				
				}
				
			}
		}		

		for(lazer in lazerGroup){
			if(lazer.y < 0){
				lazerGroup.remove(lazer);
			}
		}

		trace(highScore);

	}

	private function shootDualLazers() {

		if(FlxG.keys.justPressed.SPACE){

			leftLazer = new FlxSprite();
			rightLazer = new FlxSprite();

			leftLazer.loadGraphic(AssetPaths.laser__png, false, 9, 54);
			rightLazer.loadGraphic(AssetPaths.laser__png, false, 9, 54);

			leftLazer.color = FlxColor.CYAN;
			rightLazer.color = FlxColor.CYAN;

			leftLazer.setPosition(player.x + 20 , player.y + 20);
			rightLazer.setPosition(player.x + 80, player.y + 20);

			lazerGroup.add(leftLazer);
			lazerGroup.add(rightLazer);

			shootSound.play();

		}
			
		for(lazer in lazerGroup){
			lazer.velocity.y = -300;
			for(meteor in meteorGroup){
				if(FlxG.collide(lazer, meteor)){

					shieldPowerupChance = Random.int(1, 100);
					
					switch(shieldPowerupChance){
						case 1, 2, 3, 4, 5, 6, 7, 8, 9, 10: {
							shieldPowerupSprite = new FlxSprite();
							shieldPowerupSprite.makeGraphic(15, 15, FlxColor.CYAN);
					shieldPowerupSprite.setPosition(meteor.x + 20, meteor.y + 20);
					shieldPowerupGroup.add(shieldPowerupSprite);
						};
					}
				
					tempHighScore += 20;
					if(tempHighScore > highScore){
						highScore = tempHighScore;
					}
					
					highScoreText.text = "High Score" + tempHighScore;
					
					lazerGroup.remove(lazer);
					explosion.play();
					meteor.kill();
				
				}
			}
		}
		

		for(lazer in lazerGroup){
			if(lazer.y < 0){
				lazerGroup.remove(lazer);
			}
		}

	}

	private function shootWeapon(){
		
		/**
	 	* Able to choose from two weapons. 
	 	* one weapon enabled at a time
	 	*/
		

		if(FlxG.keys.justPressed.ONE)
			selectedWeapon = "laser";

		if(FlxG.keys.justPressed.FOUR)
			selectedWeapon = "dualLazers";
		

		switch(selectedWeapon){
			case "laser":
				shootLazer();
			case "dualLazers":
				shootDualLazers();
		}
	    
	}

}

