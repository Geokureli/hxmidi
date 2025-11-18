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
    var assets:Array<String> = [];
    var file:Null<midi.File> = null;
    var currentFile:Int = 0;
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
        
        for (asset in FlxG.assets.list(BINARY))
        {
            if (StringTools.startsWith(asset, "assets/tests/"))
                assets.push(asset);
        }
        
        if (assets.length == 0)
            throw "Could now find test midi files";
        
        assets.sort(Reflect.compare);
        
        text.fieldWidth = FlxG.width;
        text.numSpacesInTab = 4;
        text.wrap = WORD(NEVER);
        text.autoSize = false;
        add(text);
        
        final target = "assets/tests/test-empty-file.mid";
        currentFile = assets.indexOf(target);
        if (assets.length <= currentFile)
            throw 'Could not find $target';
        
        onFileSelect();
        
        // final filename = "come-together";
        // final filepath = 'assets/$filename.mid';
    }
    
    public function onFileSelect()
    {
        try
        {
            final filepath = assets[currentFile];
            file = Decoder.decodeFile(FlxG.assets.getBytes(filepath));
            
            onEventSelect();
        }
        catch(e)
        {
            file = null;
            text.text
                = 'File: ${currentFile + 1}/${assets.length} ${assets[currentFile]}'
                + '\nError decoding: ${e.message}';
        }
    }
    
    function onEventSelect()
    {
        final tracks = file.tracks;
        final events = tracks[currentTrack].events;
        final event = events[currentEvent];
        final eventStack = '$event'
            .split("Event[").join("")
            .split("ticks]:").join("ticks\n")
            .split("(").join("\n(\n")
            .split(")").join("\n)")
            .split("\n(\n)").join("()")
            .split("{ ").join("\n{\n")
            .split(" }").join("\n}")
            .split(",").join("\n,")
            .split("\n");
        
        final numErrors = Lambda.fold(tracks, (t, sum)->return sum + Lambda.count(t.events, (e)->e.data.match(Error(_))), 0);
        final numTrackErrors = Lambda.count(events, (e)->e.data.match(Error(_)));
        
        text.text
            = 'File: ${currentFile + 1}/${assets.length} ${assets[currentFile]}'
            + '\nformat: ${file.format} div: ${file.division}'
            + '\nTrack: ${currentTrack + 1}/${tracks.length} ${numErrors} Errors'
            + '\nEvent: ${currentEvent + 1}/${events.length} ${numTrackErrors} Errors'
            + '\n${addTabs(eventStack)}';
    }
    
    function addTabs(lines:Array<String>)
    {
        var tabs = 0;
        for (i=>line in lines)
        {
            inline function has(str:String) return line.indexOf(str) != -1;
            
            if (has(")") || has("}"))
                tabs--;
            
            var t = tabs;
            while(t-- > 0)
                lines[i] = '\t${lines[i]}';
            
            if (has("(") || has("{"))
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
        
        if (justPressed.ENTER)
        {
            if (pressed.SHIFT)
            {
                currentFile--;
                if (currentFile < 0)
                    currentFile = assets.length - 1;
            }
            else
            {
                currentFile++;
                if (currentFile >= assets.length)
                    currentFile = 0;
            }
            
            currentTrack = 0;
            currentEvent = 0;
            onFileSelect();
        }
        else if (file != null)
        {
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
                        else if (pressed.ALT)
                        {
                            do currentEvent = (max + (currentEvent + delta)) % max
                            while(currentEvent != 0 && false == events[currentEvent].data.match(Error(_)));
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
}