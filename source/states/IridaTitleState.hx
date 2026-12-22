package states; 

import backend.MusicBeatState;
import backend.Paths;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.system.FlxSound;
import flixel.addons.display.FlxBackdrop;
import flixel.math.FlxMath;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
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

        // Original menu music path. Add the file later:
        // assets/music/menu.ogg
        if (FlxG.sound.music == null)
            FlxG.sound.playMusic(Paths.music("menu"), 1, true);

        logo = new FlxSprite();
        logo.loadGraphic(Paths.image("menus/title/logo"));

        start = new FlxSprite();
        start.loadGraphic(Paths.image("menus/title/start"));

        glow = new FlxSprite(FlxG.width / 2 - 1164 / 2, FlxG.height);
        glow.loadGraphic(Paths.image("menus/title/start-glow"));

        spikeU = new FlxBackdrop(Paths.image("menus/title/spikes"), FlxAxes.X);
        spikeD = new FlxBackdrop(Paths.image("menus/title/spikes"), FlxAxes.X);

        var layers:Array<FlxSprite> = [
            new FlxSprite().loadGraphic(Paths.image("menus/title/bg")),
            new FlxSprite().loadGraphic(Paths.image("menus/title/pillar-3")),
            new FlxSprite().loadGraphic(Paths.image("menus/title/pillar-2")),
            new FlxSprite().loadGraphic(Paths.image("menus/title/pillar-1")),
            new FlxSprite().loadGraphic(Paths.image("menus/title/pillar-mid")),
            new FlxSprite().loadGraphic(Paths.image("menus/title/pillar-edge")),
            spikeU,
            spikeD
        ];

        for (i in 0...layers.length)
        {
            var layer = layers[i];
            layer.screenCenter();
            layer.scrollFactor.set(switch (i)
            {
                case 0: 0.2;
                case 1: 0.3;
                case 2: 0.4;
                case 3: 0.5;
                default: 1;
            }, switch (i)
            {
                case 0: 0.2;
                case 1: 0.3;
                case 2: 0.4;
                case 3: 0.5;
                default: 1;
            });
            layer.antialiasing = true;
            add(layer);
        }

        // Logo position is controlled in update, matching the original script.
        logo.x = (FlxG.width - logo.width) / 2;
        logo.y = (FlxG.height - logo.height) / 2 - 50;

        start.antialiasing = true;
        glow.antialiasing = true;
        start.setPosition(glow.x + 382, glow.y + 114);
        start.scrollFactor.set();
        glow.scrollFactor.set();
        glow.blend = BlendMode.ADD;
        glow.color = 0xFFFF004C;

        // Keep the decorative spikes moving in opposite directions.
        spikeU.scrollFactor.set(0, 0);
        spikeD.scrollFactor.set(0, 0);
        spikeU.velocity.x = -30;
        spikeD.velocity.x = 30;
        spikeU.setPosition((FlxG.width - spikeU.width) / 2, -spikeU.height);
        spikeD.setPosition((FlxG.width - spikeD.width) / 2, FlxG.height);
        spikeU.flipY = false;
        spikeD.flipY = true;
        spikeU.antialiasing = true;
        spikeD.antialiasing = true;

        add(start);
        add(logo);
        add(glow);

        var vignette = new FlxSprite();
        vignette.loadGraphic(Paths.image("menus/title/vignette"));
        vignette.screenCenter();
        vignette.scrollFactor.set();
        vignette.antialiasing = true;
        add(vignette);

        FlxG.camera.zoom = 1.25;
        spikeU.alpha = 0;
        spikeD.alpha = 0;
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        var targetX:Float = entered ? 0 : (FlxG.mouse.screenX - FlxG.width / 2) * 0.015;
        var targetY:Float = entered ? 0 : (FlxG.mouse.screenY - 6 - FlxG.height / 2) * 0.015;
        var smooth:Float = Math.min(1, elapsed * 8);

        FlxG.camera.scroll.x = FlxMath.lerp(FlxG.camera.scroll.x, targetX, smooth);
        FlxG.camera.scroll.y = FlxMath.lerp(FlxG.camera.scroll.y, targetY, smooth);

        FlxG.camera.zoom = FlxMath.lerp(FlxG.camera.zoom, 1.25, 0.04);
        logo.y = FlxMath.lerp(logo.y, FlxG.height / 2 - logo.height / 2 + (entered ? 0 : -50), 0.04);

        glow.y = FlxMath.lerp(glow.y, entered ? FlxG.height : FlxG.height - 316, 0.04);
        start.setPosition(glow.x + 382, glow.y + 114);

        spikeU.alpha = FlxMath.lerp(spikeU.alpha, entered ? 0 : 1, 0.04);
        spikeD.alpha = spikeU.alpha;
        spikeU.y = FlxMath.lerp(spikeU.y, entered ? -spikeU.height : 0, 0.04);
        spikeD.y = FlxMath.lerp(spikeD.y, entered ? FlxG.height : FlxG.height - spikeD.height, 0.04);

        if (entered)
        {
            glow.alpha = FlxMath.lerp(glow.alpha, 0.1, 0.04);
            return;
        }

        if (controls.ACCEPT || FlxG.mouse.justPressed)
            acceptTitle();
    }

    function acceptTitle():Void
    {
        if (entered) return;
        entered = true;

        glow.color = FlxColor.WHITE;

        // Original confirm sound path. Add the file later:
        // assets/sounds/menu/confirm.ogg
        var confirm:FlxSound = FlxG.sound.load(Paths.sound("menu/confirm"));
        confirm.play(true);
        var duration:Float = confirm.length > 0 ? confirm.length / 1000 : 0.5;

        FlxG.camera.fade(FlxColor.BLACK, duration, false);

        new FlxTimer().start(duration, function(_)
        {
            FlxG.switchState(new MainMenuState());
        });
    }
}
