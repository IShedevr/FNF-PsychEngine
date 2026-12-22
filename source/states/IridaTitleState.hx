package states;

import backend.MusicBeatState;
import backend.Paths;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.display.FlxBackdrop;
import flixel.math.FlxMath;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;

import openfl.display.BlendMode;

class IridaTitleState extends MusicBeatState
{
    var logo:FlxSprite;
    var start:FlxSprite;
    var glow:FlxSprite;

    var spikeU:FlxBackdrop;
    var spikeD:FlxBackdrop;

    var entered:Bool = false;

    override public function create():Void
    {
        super.create();

        FlxG.mouse.visible = true;

        // Фоновая музыка. Файл добавим позднее.
        // Paths.music("menu")

        if (FlxG.sound.music == null)
        {
            // Музыка пока не запускается, чтобы не было ошибки
            // при отсутствии аудиофайла.
        }

        // Основные фоновые слои
        var bg = createImage("menus/title/bg");
        bg.scrollFactor.set(0.2, 0.2);

        var pillar3 = createImage("menus/title/pillar-3");
        pillar3.scrollFactor.set(0.3, 0.3);

        var pillar2 = createImage("menus/title/pillar-2");
        pillar2.scrollFactor.set(0.4, 0.4);

        var pillar1 = createImage("menus/title/pillar-1");
        pillar1.scrollFactor.set(0.5, 0.5);

        var pillarMid = createImage("menus/title/pillar-mid");
        pillarMid.scrollFactor.set(1, 1);

        var pillarEdge = createImage("menus/title/pillar-edge");
        pillarEdge.scrollFactor.set(1, 1);

        // Движущиеся шипы
        spikeU = new FlxBackdrop(Paths.image("menus/title/spikes"), FlxAxes.X);
        spikeD = new FlxBackdrop(Paths.image("menus/title/spikes"), FlxAxes.X);

        add(spikeU);
        add(spikeD);

        spikeU.velocity.x = -30;
        spikeD.velocity.x = 30;

        spikeU.flipY = false;
        spikeD.flipY = true;

        spikeU.scrollFactor.set(0, 0);
        spikeD.scrollFactor.set(0, 0);

        spikeU.setPosition(0, -spikeU.height);
        spikeD.setPosition(0, FlxG.height);

        // Логотип
        logo = createImage("menus/title/logo");

        // Свечение
        glow = new FlxSprite();
        glow.loadGraphic(Paths.image("menus/title/start-glow"));
        glow.x = FlxG.width / 2 - glow.width / 2;
        glow.y = FlxG.height;
        glow.color = 0xFFFF004C;
        glow.blend = BlendMode.ADD;
        glow.antialiasing = ClientPrefs.data.antialiasing;
        add(glow);

        // Кнопка начала
        start = createImage("menus/title/start");
        start.setPosition(glow.x + 382, glow.y + 114);

        // Виньетка поверх сцены
        var vignette = createImage("menus/title/vignette");
        vignette.scrollFactor.set(0, 0);

        FlxG.camera.zoom = 1.25;

        spikeU.alpha = 0;
        spikeD.alpha = 0;
    }

    function createImage(path:String):FlxSprite
    {
        var sprite = new FlxSprite();
        sprite.loadGraphic(Paths.image(path));
        sprite.antialiasing = ClientPrefs.data.antialiasing;
        sprite.screenCenter();
        add(sprite);
        return sprite;
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        // Параллакс от движения мыши
        var targetX = entered ? 0 :
            (FlxG.mouse.screenX - FlxG.width / 2) * 0.015;

        var targetY = entered ? 0 :
            (FlxG.mouse.screenY - 6 - FlxG.height / 2) * 0.015;

        FlxG.camera.scroll.x = FlxMath.lerp(
            FlxG.camera.scroll.x,
            targetX,
            elapsed * 8
        );

        FlxG.camera.scroll.y = FlxMath.lerp(
            FlxG.camera.scroll.y,
            targetY,
            elapsed * 8
        );

        if (!entered && (controls.ACCEPT || FlxG.mouse.justPressed))
        {
            enterGame();
        }

        FlxG.camera.zoom = FlxMath.lerp(
            FlxG.camera.zoom,
            1.25,
            0.04
        );

        logo.y = FlxMath.lerp(
            logo.y,
            FlxG.height / 2 - logo.height / 2 + (entered ? 0 : -50),
            0.04
        );

        glow.y = FlxMath.lerp(
            glow.y,
            entered ? FlxG.height : FlxG.height - 316,
            0.04
        );

        start.setPosition(glow.x + 382, glow.y + 114);

        spikeU.alpha = FlxMath.lerp(
            spikeU.alpha,
            entered ? 0 : 1,
            0.04
        );

        spikeD.alpha = spikeU.alpha;

        spikeU.y = FlxMath.lerp(
            spikeU.y,
            entered ? -spikeU.height : 0,
            0.04
        );

        spikeD.y = FlxMath.lerp(
            spikeD.y,
            entered ? FlxG.height : FlxG.height - spikeD.height,
            0.04
        );

        if (entered)
        {
            glow.alpha = FlxMath.lerp(glow.alpha, 0.1, 0.04);
        }
    }

    function enterGame():Void
    {
        if (entered) return;

        entered = true;
        glow.color = FlxColor.WHITE;

        // Звук подтверждения добавим позднее:
        // Paths.sound("menu/confirm")

        FlxG.camera.fade(FlxColor.BLACK, 0.8, false);

        new FlxTimer().start(0.8, function(timer:FlxTimer)
        {
            MusicBeatState.switchState(new MainMenuState());
        });
    }
}