package midi.utils;

import flash.utils.ByteArray;
import midi.File;
import midi.Track;
import midi.data.Byte;
import midi.data.ControllerID;
import midi.data.FileFormat;
import midi.data.Key;
import midi.data.ManufacturerID;
import midi.data.MetaEventByte;
import midi.data.Pitch;
import midi.data.SysExEventBytes;
import midi.data.Tempo;
import midi.data.VoiceEventByte;
import midi.events.Event;
import midi.events.MetaEvent;
import midi.events.SysExEvent;
import midi.events.VoiceEvent;

class Decoder
{
	public static var MIDI_FILE_HEADER_TAG:UInt = 0x4D546864; // MThd
	public static var MIDI_FILE_HEADER_SIZE:UInt = 0x00000006;
	public static var MIDI_TRACK_HEADER_TAG:UInt = 0x4D54726B; // MTrk
	
	static public function decodeFile(data:ByteArray):File
	{
		data.endian = flash.utils.Endian.BIG_ENDIAN;
		final head = data.readInt();
		if (head != cast(MIDI_FILE_HEADER_TAG))
			throw 'Invalid MIDI header tag: expected 0x4D546864 (MThd) got $head';
		
		if (data.readInt() != cast(MIDI_FILE_HEADER_SIZE))
			throw "Invalid MIDI header size: expected 0x00000006";
		
		final format = new FileFormat(data.readShort());
		final numTracks:UInt = data.readShort();
		final timeDivision:UInt = data.readShort();
		
		final tracks:Array<Track> = new Array<Track>();
		
		// decode tracks
		for (i in 0...numTracks) {
			
			final trackHeader = data.readInt();
			
			// last byte might be a null byte
			if (data.bytesAvailable == 0)	break;
			
			if (trackHeader != cast(MIDI_TRACK_HEADER_TAG)) {
				throw 'Invalid MIDI track header tag at track $i: expected 0x4D54726B (MTrk) got 0x${StringTools.hex(trackHeader)}';
			}
			
			final trackSize = data.readInt();
			final trackData = new TrackBytes();
			data.readBytes(trackData, 0, trackSize);
			final track = decodeTrack(trackData);
			tracks.push(track);
		}
		
		return new File(format, timeDivision, tracks);
	}
	
	static public function decodeTrack(data:TrackBytes):Track
	{
		final events = new Array<Event>();
		
		var trackTime = 0;
		var prev:UInt = 0;
		while (data.position < data.length)
		{
			final eventDelta = data.readVariableLengthUInt();
			
			trackTime += eventDelta;
			
			if (VoiceEventByte.isValid(data[data.position]))
				prev = data[data.position];
			
			final eventData = data.readEventData(true, prev);
			events.push({ time: trackTime, data: eventData });
		}
		
		return new Track(events);
	}
}

@:forward(position, length)
private abstract TrackBytes(ByteArray) to ByteArray
{
	inline public function new()
	{
		this = new ByteArray();
	}
	
	inline public function read():Byte
	{
		// return this.readByte();
		return this.readUnsignedByte();
	}
	
	inline public function readUnsigned():Byte
	{
		return this.readUnsignedByte();
	}
	
	inline public function readInt16():Int
	{
		final a = read();
		final b = read();
		return (a << 8) | b;
	}
	
	inline public function readUInt16():UInt
	{
		final a = readUnsigned();
		final b = readUnsigned();
		final c = readUnsigned();
		return (a << 16) | (b << 8) | c;
	}
	
	inline public function readInt24():Int
	{
		final a = read();
		final b = read();
		final c = read();
		return (a << 16) | (b << 8) | c;
	}
	
	inline public function readUInt24():UInt
	{
		final a = readUnsigned();
		final b = readUnsigned();
		final c = readUnsigned();
		return (a << 16) | (b << 8) | c;
	}
	
	overload public inline extern function readBytes(len = 0)
	{
		return readBytes(0, len);
	}
	
	overload public inline extern function readBytes(offset, len)
	{
		final bytes = new ByteArray();
		this.readBytes(bytes, offset, len);
		return bytes;
	}
	
	inline public function readPitch():Pitch
	{
		return new Pitch(readUnsigned());
	}
	
	inline public function readController():ControllerID
	{
		return new ControllerID(readUnsigned());
	}
	
	inline public function readTempo():Tempo
	{
		return new Tempo(readUInt24());
	}
	
	inline public function readKey():Key
	{
		return new Key(read(), read());
	}
	
	public function readUtf(bytesLength:Int)
	{
		return this.readUTFBytes(bytesLength);
	}
	
	public function readVariableLengthUInt():UInt {
		
		var value = 0;
		while(this.bytesAvailable > 0) {
			
			final byte = read();
			value = (value << 7) | (byte & 0x7F);
			
			if (byte & 0x80 == 0)
				break;
		}
		
		return value;
	}
	
	public function readEventData(inFile:Bool = false, ?previousStatusByte:UInt):EventData
	{
		var byte = read();
		
		// for midi running status: see http://everything2.com/user/arfarf/writeups/MIDI+running+status
		if (inFile && VoiceEventByte.isValid(byte) == false)
		{
			this.position--;
			if (previousStatusByte == null)
				throw "previousStatusByte is null";
			byte = previousStatusByte;
		}
		
		// MIDI Realtime messages can appear ANYWHERE, even
		// between the two data bytes of a Voice message.
		// TODO: set up handling of real time messages
		
		final type = new VoiceEventByte(byte);
		return switch type
		{
			case NOTE_OFF        : Voice(NoteOff        (byte.lsb, readPitch(), readUnsigned()));
			case NOTE_ON         : Voice(NoteOn         (byte.lsb, readPitch(), readUnsigned()));
			case KEY_PRESSURE    : Voice(KeyPressure    (byte.lsb, readPitch(), readUnsigned()));
			case CONTROL_CHANGE  : Voice(ControlChange  (byte.lsb, readController(), readUnsigned()));
			case PITCH_BEND      : Voice(PitchBend      (byte.lsb, readInt16()));
			case PROGRAM_CHANGE  : Voice(ProgramChange  (byte.lsb, readUnsigned()));
			case CHANNEL_PRESSURE: Voice(ChannelPressure(byte.lsb, readUnsigned()));
			case SYSTEM          : readMidiSystemEvent(new SysExEventBytes(byte.lsb), inFile);
		}
	}
	
	function readMidiSystemEvent(type:SysExEventBytes, inFile = false):EventData
	{
		return switch type
		{
			case SYS_EX_START  : SysEx(readSysExStartEvent());
			case MIDI_TIME_CODE: SysEx(MidiTimeCode);
			case SONG_POSITION : SysEx(SongPosition(read(), read()));
			case SONG_SELECT   : SysEx(SongSelect(read()));
			case TUNE_REQUEST  : SysEx(TuneRequest);
			case SYS_EX_END    : SysEx(SysExEnd);
			case TIMING_CLOCK  : SysEx(TimingClock);
			case START         : SysEx(Start);
			case CONTINUE      : SysEx(Continue);
			case STOP          : SysEx(Stop);
			case ACTIVE_SENSING: SysEx(ActiveSensing);
			case SYSTEM_RESET  if (inFile): Meta(readMetaEvent());
			case SYSTEM_RESET : SysEx(SystemReset);
		}
	}
	
	function readSysExStartEvent():SysExEvent
	{
		final len:UInt = readVariableLengthUInt();
		
		// read all but the last 0xF7 into the data bytes for this SysEx
		// final bytes = readBytes(len - 1);
		final result = switch read()
		{
			case byte if (0x7E == byte || 0x7F == byte):
				final channel = switch read()
				{
					case 0x7F: All;
					case channel: Id(channel);
				}
				Universal(0x7F == byte, channel, readBytes(len - 3));
			case byte:
				Manufacturer(new ManufacturerID(byte), readBytes(len - 2));
		}
		
		// gobble the trailing 0xF7
		final trailing = readUnsigned();
		if (trailing != 0xF7)
			throw 'SysEx messages must be terminated by 0xF7, found: 0x$trailing';
		
		return SysExStart(result);
	}
	
	function readMetaEvent():MetaEvent
	{
		// Every event has a length byte, even END_OF_TRACK
		return switch [new MetaEventByte(read()), readVariableLengthUInt()]
		{
			case [SEQUENCE_NUM      , 2  ]: SequenceNumber   (readInt16());
			case [TEXT              , len]: Text             (readUtf(len));
			case [COPYRIGHT         , len]: Copyright        (readUtf(len));
			case [TRACK_NAME        , len]: TrackName        (readUtf(len));
			case [INSTRUMENT_NAME   , len]: InstrumentName   (readUtf(len));
			case [LYRIC             , len]: Lyric            (readUtf(len));
			case [MARKER            , len]: Marker           (readUtf(len));
			case [CUE_POINT         , len]: CuePoint         (readUtf(len));
			case [CHANNEL_PREFIX    , 1  ]: ChannelPrefix    (readUnsigned());
			case [MIDI_PORT         , 1  ]: MidiPort         (readUnsigned());
			case [END_OF_TRACK      , 0  ]: EndOfTrack       ;
			case [SET_TEMPO         , 3  ]: SetTempo         (readTempo());
			case [SMPTE_OFFSET      , 5  ]: SmpteOffset      (readUnsigned(), readUnsigned(), readUnsigned(), readUnsigned(), readUnsigned());
			case [KEY_SIGNATURE     , 2  ]: KeySignature     (readKey());
			case [TIME_SIGNATURE    , 4  ]: TimeSignature    (readUnsigned(), 1 << readUnsigned(), readUnsigned(), readUnsigned());
			case [SEQUENCER_SPECIFIC, 2  ]: SequencerSpecific(read(), read());
			case [SEQUENCER_SPECIFIC, 4  ]: SequencerSpecific(readInt24(), read());
			case [type, length]:
				throw 'Unexpected $type length: $length';
		}
	}
	
	@:arrayAccess @:noCompletion private inline function get(index:Int):Int
	{
		return this[index];
	}
}