package;

import flixel.FlxG;
import flixel.text.FlxBitmapText;
import midi.File;
import midi.utils.Decoder;

using StringTools;

class Main extends openfl.display.Sprite
{
	public function new()
	{
		super();
		addChild(new flixel.FlxGame(400, 300, PlayState));
	}
}

class PlayState extends flixel.FlxState
{
    var file:midi.File;
    var currentTrack:Int = 0;
    var currentEvent:Int = 0;
    final text = new FlxBitmapText();
    var uTime = 0.0;
    var dTime = 0.0;
    var lTime = 0.0;
    var rTime = 0.0;
    
    public function new ()
    {
        super();
    }
    
    override function create()
    {
        super.create();
        
        // final filename = "notes";
        final filename = "come-together";
        file = Decoder.decodeFile(FlxG.assets.getBytes('assets/$filename.mid'));
        text.fieldWidth = FlxG.width;
        text.numSpacesInTab = 4;
        add(text);
        
        trace('div: ${file.division}');
        
        onEventSelect();
    }
    
    function onEventSelect()
    {
        final tracks = file.tracks;
        final events = tracks[currentTrack].events;
        final event = events[currentEvent];
        final eventStack = '$event'
            .split(":").join(":\n")
            // .split("(").join("\n(\n")
            // .split(")").join("\n)")
            // .split("{ ").join("\n{\n")
            // .split(" }").join("\n}")
            .split("\n");
        
        text.text
            = 'Track: ${currentTrack + 1}/${tracks.length}'
            + '\nEvent: ${currentEvent + 1}/${events.length}'
            + '\n${addTabs(eventStack)}';
    }
    
    function addTabs(lines:Array<String>)
    {
        var tabs = 0;
        for (i=>line in lines)
        {
            inline function has(str:String) return line.indexOf(str) != -1;
            
            if (has(")") || has("]") || has("}"))
                tabs--;
            
            var t = tabs;
            while(t-- > 0)
                lines[i] = '\t${lines[i]}';
            
            if (has("(") || has("[")|| has("{"))
                tabs++;
        }
        return lines.join("\n");
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        
        final pressed = FlxG.keys.pressed;
        final justPressed = FlxG.keys.justPressed;
        // final REPEAT = pressed.SHIFT ? 0.05 : 0.25;
        final REPEAT = 0.25;
        
        if (pressed.UP != pressed.DOWN)
        {
            if (justPressed.UP)
                uTime = REPEAT;
            else if (pressed.UP)
                uTime += elapsed;
            
            if (justPressed.DOWN)
                dTime = REPEAT;
            else if (pressed.DOWN)
                dTime += elapsed;
            
            var delta = 0;
            if (dTime >= REPEAT)
            {
                dTime -= REPEAT;
                delta++;
            }
            
            if (uTime >= REPEAT)
            {
                uTime -= REPEAT;
                delta--;
            }
            
            if (delta != 0)
            {
                final max = file.tracks.length;
                currentTrack = (max + (currentTrack + delta)) % max;
                currentEvent = 0;
                onEventSelect();
            }
        }
        else
        {
            uTime = 0;
            dTime = 0;
            if (pressed.LEFT != pressed.RIGHT)
            {
                if (justPressed.LEFT)
                    lTime = REPEAT;
                else if (pressed.LEFT)
                    lTime += elapsed;
                
                if (justPressed.RIGHT)
                    rTime = REPEAT;
                else if (pressed.RIGHT)
                    rTime += elapsed;
                
                var delta = 0;
                if (lTime >= REPEAT)
                {
                    lTime -= REPEAT;
                    delta--;
                }
                
                if (rTime >= REPEAT)
                {
                    rTime -= REPEAT;
                    delta++;
                }
                
                if (delta != 0)
                {
                    final events = file.tracks[currentTrack].events;
                    final max = events.length;
                    if (pressed.SHIFT)
                    {
                        do currentEvent = (max + (currentEvent + delta)) % max
                        while(currentEvent != 0 && events[currentEvent].data.match(Voice(NoteOn(_, _, _)) | Voice(NoteOff(_, _, _))));
                    }
                    else
                        currentEvent = (max + (currentEvent + delta)) % max;
                    onEventSelect();
                }
            }
            else
            {
                lTime = 0;
                rTime = 0;
            }
        }
    }
}