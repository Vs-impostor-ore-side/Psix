package states;

import flixel.addons.display.FlxBackdrop;
import flixel.effects.FlxFlicker;
import lime.app.Application;
import states.editors.MasterEditorMenu;
import options.OptionsState;
import openfl.system.System;

class MainMenuState extends MusicBeatState
{
	public static var psychEngineVersion:String = '1.0.0';
	public static var curSelected:Int = 0;
	var allowMouse:Bool = true;

	var menuItems:FlxTypedGroup<FlxSprite>;
	var menuTexts:FlxTypedGroup<FlxText>;

	var optionShit:Array<String> = [
		'story_mode', 'credits',
		'freeplay',   'settings',
		'shop',       'telegram'
	];

	var buttonLabels:Array<String> = [
		'STORY MODE', 'CREDITS',
		'FREEPLAY',   'SETTINGS',
		'SHOP',       ''
	];

	var webButton:FlxSprite;
	var selectedSomethin:Bool = false;
	var buttonFont:String = "AmaticSC-Regular.ttf";

	// Элементы верхней правой панели
	var timeText:FlxText;
	var beansText:FlxText;
	var beanIcon:FlxSprite;

	// Таймер для редкого обновления текста времени (12 раз в секунду)
	var timeUpdateTimer:Float = 0;

	override function create()
	{
		super.create();

		#if MODS_ALLOWED
		Mods.pushGlobalMods();
		Mods.loadTopMod();
		#end

		#if DISCORD_ALLOWED
		DiscordClient.changePresence("In the Menus", null);
		#end

		persistentUpdate = persistentDraw = true;

		if (FlxG.save.data.beans == null) FlxG.save.data.beans = 0;
		if (FlxG.save.data.playTime == null) FlxG.save.data.playTime = 0.0;

		// 1. ТРЁХСЛОЙНЫЙ ПАРАЛЛАКС-КОСМОС В ИЛЛЮМИНАТОРЕ (повтор только по X для экономии памяти)
		var starsBack:FlxBackdrop = new FlxBackdrop(Paths.image('mainmenu/stars_back'), X);
		starsBack.velocity.set(-10, 0);
		add(starsBack);

		var starsMid:FlxBackdrop = new FlxBackdrop(Paths.image('mainmenu/stars_mid'), X);
		starsMid.velocity.set(-22, 0);
		add(starsMid);

		var starsFront:FlxBackdrop = new FlxBackdrop(Paths.image('mainmenu/stars_front'), X);
		starsFront.velocity.set(-40, 0);
		add(starsFront);

		// 2. ФОН С ПРОЗРАЧНЫМ ИЛЛЮМИНАТОРОМ
		var bgPanel:FlxSprite = new FlxSprite(0, 0).loadGraphic(Paths.image('mainmenu/bg_panel'));
		bgPanel.setGraphicSize(FlxG.width, FlxG.height);
		bgPanel.updateHitbox();
		bgPanel.antialiasing = ClientPrefs.data.antialiasing;
		add(bgPanel);

		// 3. ВЕРХНЯЯ ПРАВАЯ ПЛАШКА: ВРЕМЯ В ИГРЕ И ВАЛЮТА (по центру плашки)
		timeText = new FlxText(635, 136, 350, "TIME: " + formatPlayTime(FlxG.save.data.playTime), 36);
		timeText.setFormat(Paths.font(buttonFont), 36, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		timeText.borderSize = 2;
		add(timeText);

		beanIcon = new FlxSprite(965, 122).loadGraphic(Paths.image('mainmenu/bean'));
		beanIcon.antialiasing = ClientPrefs.data.antialiasing;
		add(beanIcon);

		beansText = new FlxText(1035, 136, 160, Std.string(FlxG.save.data.beans), 38);
		beansText.setFormat(Paths.font(buttonFont), 38, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		beansText.borderSize = 2;
		add(beansText);

		// 4. КНОПКИ И ТЕКСТ НА НИХ
		menuItems = new FlxTypedGroup<FlxSprite>();
		add(menuItems);

		menuTexts = new FlxTypedGroup<FlxText>();
		add(menuTexts);

		var startX:Float = 110;
		var startY:Float = 365;
		var spacingX:Float = 215;
		var spacingY:Float = 80;

		for (i in 0...optionShit.length)
		{
			var col:Int = i % 2;
			var row:Int = Math.floor(i / 2);
			var posX:Float = startX + (col * spacingX);
			var posY:Float = startY + (row * spacingY);

			var btn:FlxSprite = new FlxSprite(posX, posY);

			if (optionShit[i] == 'telegram')
			{
				btn.loadGraphic(Paths.image('mainmenu/btn_telegram'));
				btn.x += 5;
				btn.y -= 4;
			}
			else
				btn.loadGraphic(Paths.image('mainmenu/button_base'));

			btn.antialiasing = ClientPrefs.data.antialiasing;
			btn.ID = i;
			menuItems.add(btn);

			var label:FlxText = new FlxText(posX, posY, btn.width, buttonLabels[i], 36);
			label.setFormat(Paths.font(buttonFont), 36, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
			label.borderSize = 2;
			label.y = posY + (btn.height - label.height) / 2;
			label.ID = i;
			menuTexts.add(label);
		}

		// 5. ВТОРАЯ КРУГЛАЯ КНОПКА (ГЛОБУС)
		webButton = new FlxSprite(startX + spacingX + 100, startY + (2 * spacingY) - 4);
		webButton.loadGraphic(Paths.image('mainmenu/btn_web'));
		webButton.antialiasing = ClientPrefs.data.antialiasing;
		add(webButton);

		// Версия движка и FNF
		var psychVer:FlxText = new FlxText(12, FlxG.height - 44, 0, "Psych Engine v" + psychEngineVersion, 12);
		psychVer.scrollFactor.set();
		psychVer.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(psychVer);

		var fnfVer:FlxText = new FlxText(12, FlxG.height - 24, 0, "Friday Night Funkin' v" + Application.current.meta.get('version'), 12);
		fnfVer.scrollFactor.set();
		fnfVer.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(fnfVer);

		changeItem(0);
		addTouchPad('NONE', 'E');
	}

	override function update(elapsed:Float)
	{
		// Проверка и обновление таймера 12 раз в секунду
		timeUpdateTimer += elapsed;
		if (timeUpdateTimer >= (1.0 / 12.0))
		{
			timeUpdateTimer = 0;
			var newTimeStr:String = "TIME: " + formatPlayTime(FlxG.save.data.playTime);
			if (timeText.text != newTimeStr)
				timeText.text = newTimeStr;
		}

		if (FlxG.sound.music.volume < 0.8)
			FlxG.sound.music.volume = Math.min(FlxG.sound.music.volume + 0.5 * elapsed, 0.8);

		if (!selectedSomethin)
		{
			if (controls.UI_UP_P) changeItem(-2);
			if (controls.UI_DOWN_P) changeItem(2);
			if (controls.UI_LEFT_P) changeItem(-1);
			if (controls.UI_RIGHT_P) changeItem(1);

			if (allowMouse)
			{
				for (item in menuItems)
				{
					if (FlxG.mouse.overlaps(item))
					{
						if (curSelected != item.ID)
						{
							curSelected = item.ID;
							changeItem(0);
						}
						if (FlxG.mouse.justPressed)
						{
							selectCurrentItem();
						}
					}
				}

				if (FlxG.mouse.overlaps(webButton))
				{
					webButton.scale.set(1.08, 1.08);
					webButton.color = FlxColor.WHITE;
					if (FlxG.mouse.justPressed)
						CoolUtil.browserLoad('https://ваш-сайт.com');
				}
				else
				{
					webButton.scale.set(1.0, 1.0);
					webButton.color = 0xFFCCCCCC;
				}
			}

			if (controls.BACK)
			{
				FlxG.save.flush();
				selectedSomethin = true;
				FlxG.sound.play(Paths.sound('cancelMenu'));
				MusicBeatState.switchState(new TitleState());
			}

			if (controls.ACCEPT)
			{
				selectCurrentItem();
			}
			else if (controls.justPressed('debug_1') || touchPad.buttonE.justPressed)
			{
				FlxG.save.flush();
				selectedSomethin = true;
				MusicBeatState.switchState(new MasterEditorMenu());
			}
		}

		super.update(elapsed);
	}

	function formatPlayTime(totalSeconds:Float):String
	{
		var secs:Int = Math.floor(totalSeconds);
		var hours:Int = Math.floor(secs / 3600);
		var mins:Int = Math.floor((secs % 3600) / 60);
		var remSecs:Int = secs % 60;

		var hStr:String = (hours < 10 ? "0" : "") + hours;
		var mStr:String = (mins < 10 ? "0" : "") + mins;
		var sStr:String = (remSecs < 10 ? "0" : "") + remSecs;

		return '$hStr:$mStr:$sStr';
	}

	function selectCurrentItem()
	{
		FlxG.save.flush();
		FlxG.sound.play(Paths.sound('confirmMenu'));
		selectedSomethin = true;

		var item:FlxSprite = menuItems.members[curSelected];
		var txt:FlxText = menuTexts.members[curSelected];
		var option:String = optionShit[curSelected];

		FlxFlicker.flicker(txt, 1, 0.06, false, false);
		FlxFlicker.flicker(item, 1, 0.06, false, false, function(flick:FlxFlicker)
		{
			switch (option)
			{
				case 'story_mode':
					MusicBeatState.switchState(new StoryMenuState());
				case 'freeplay':
					MusicBeatState.switchState(new FreeplayState());
				case 'credits':
					MusicBeatState.switchState(new CreditsState());
				case 'settings':
					MusicBeatState.switchState(new OptionsState());
					OptionsState.onPlayState = false;
					if (PlayState.SONG != null)
					{
						PlayState.SONG.arrowSkin = null;
						PlayState.SONG.splashSkin = null;
						PlayState.stageUI = 'normal';
					}
				case 'shop':
					// MusicBeatState.switchState(new ShopState());
					selectedSomethin = false;
					item.visible = true;
					txt.visible = true;
				case 'telegram':
					CoolUtil.browserLoad('https://t.me');
					selectedSomethin = false;
					item.visible = true;
			}
		});
	}

	function changeItem(change:Int = 0)
	{
		curSelected = FlxMath.wrap(curSelected + change, 0, optionShit.length - 1);
		FlxG.sound.play(Paths.sound('scrollMenu'));

		for (i in 0...menuItems.length)
		{
			var item:FlxSprite = menuItems.members[i];
			var txt:FlxText = menuTexts.members[i];

			if (i == curSelected)
			{
				item.color = FlxColor.WHITE;
				item.scale.set(1.06, 1.06);
				txt.color = FlxColor.YELLOW;
				txt.scale.set(1.06, 1.06);
			}
			else
			{
				item.color = 0xFFBBBBBB;
				item.scale.set(1.0, 1.0);
				txt.color = FlxColor.WHITE;
				txt.scale.set(1.0, 1.0);
			}
		}
	}

	override function destroy()
	{
		super.destroy();
		System.gc();
	}
}
