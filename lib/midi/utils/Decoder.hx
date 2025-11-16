package midi.utils;

import haxe.io.Bytes;
import midi.File;
import midi.Track;
import midi.data.Byte;
import midi.data.ByteReader;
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
	
	static public function decodeFile(bytes:Bytes):File
	{
		final data = new ByteReader(bytes);
		final head = data.readInt();
		if (head != cast(MIDI_FILE_HEADER_TAG))
			throw 'Invalid MIDI header tag: expected 0x4D546864 (MThd) got $head';
		
		if (data.readInt() != cast(MIDI_FILE_HEADER_SIZE))
			throw "Invalid MIDI header size: expected 0x00000006";
		
		final format = new FileFormat(data.readUInt16());
		final numTracks:UInt = data.readUInt16();
		final timeDivision:UInt = data.readUInt16();
		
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
			final track = decodeTrack(data.readBytes(trackSize));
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

@:forward
abstract TrackBytes(ByteReader) from ByteReader
{
	inline public function new(bytes)
	{
		this = new ByteReader(bytes);
	}
	
	@:arrayAccess inline public function get(position:UInt):Byte
	{
		return this.get(position);
	}
	
	inline public function readPitch():Pitch
	{
		return new Pitch(this.read());
	}
	
	inline public function readController():ControllerID
	{
		return new ControllerID(this.read());
	}
	
	inline public function readTempo():Tempo
	{
		return new Tempo(this.readUInt24());
	}
	
	inline public function readKey():Key
	{
		return new Key(this.read(), this.read());
	}
	
	public function readEventData(inFile:Bool = false, ?previousStatusByte:UInt):EventData
	{
		var byte = this.read();
		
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
			case NOTE_OFF        : Voice(NoteOff        (byte.lsb, readPitch(), this.read()));
			case NOTE_ON         : Voice(NoteOn         (byte.lsb, readPitch(), this.read()));
			case KEY_PRESSURE    : Voice(KeyPressure    (byte.lsb, readPitch(), this.read()));
			case CONTROL_CHANGE  : Voice(ControlChange  (byte.lsb, readController(), this.read()));
			case PITCH_BEND      : Voice(PitchBend      (byte.lsb, this.readInt16()));
			case PROGRAM_CHANGE  : Voice(ProgramChange  (byte.lsb, this.read()));
			case CHANNEL_PRESSURE: Voice(ChannelPressure(byte.lsb, this.read()));
			case SYSTEM          : readMidiSystemEvent(new SysExEventBytes(byte.lsb), inFile);
		}
	}
	
	function readMidiSystemEvent(type:SysExEventBytes, inFile = false):EventData
	{
		return switch type
		{
			case SYS_EX_START  : SysEx(readSysExStartEvent());
			case MIDI_TIME_CODE: SysEx(MidiTimeCode);
			case SONG_POSITION : SysEx(SongPosition(this.read(), this.read()));
			case SONG_SELECT   : SysEx(SongSelect(this.read()));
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
		final len:UInt = this.readVariableLengthUInt();
		
		// read all but the last 0xF7 into the data bytes for this SysEx
		// final bytes = readBytes(len - 1);
		final result = switch this.read()
		{
			case byte if (0x7E == byte || 0x7F == byte):
				final channel = switch this.read()
				{
					case 0x7F: All;
					case channel: Id(channel);
				}
				Universal(0x7F == byte, channel, this.readBytes(len - 3).bytes);
			case byte:
				Manufacturer(new ManufacturerID(byte), this.readBytes(len - 2).bytes);
		}
		
		// gobble the trailing 0xF7
		final trailing = this.read();
		if (trailing != 0xF7)
			throw 'SysEx messages must be terminated by 0xF7, found: 0x$trailing';
		
		return SysExStart(result);
	}
	
	function readMetaEvent():MetaEvent
	{
		// Every event has a length byte, even END_OF_TRACK
		return switch [new MetaEventByte(this.read()), this.readVariableLengthUInt()]
		{
			case [SEQUENCE_NUM      , 2  ]: SequenceNumber   (this.readInt16());
			case [TEXT              , len]: Text             (this.readUtf(len));
			case [COPYRIGHT         , len]: Copyright        (this.readUtf(len));
			case [TRACK_NAME        , len]: TrackName        (this.readUtf(len));
			case [INSTRUMENT_NAME   , len]: InstrumentName   (this.readUtf(len));
			case [LYRIC             , len]: Lyric            (this.readUtf(len));
			case [MARKER            , len]: Marker           (this.readUtf(len));
			case [CUE_POINT         , len]: CuePoint         (this.readUtf(len));
			case [CHANNEL_PREFIX    , 1  ]: ChannelPrefix    (this.read());
			case [MIDI_PORT         , 1  ]: MidiPort         (this.read());
			case [END_OF_TRACK      , 0  ]: EndOfTrack       ;
			case [SET_TEMPO         , 3  ]: SetTempo         (readTempo());
			case [SMPTE_OFFSET      , 5  ]: SmpteOffset      (this.read(), this.read(), this.read(), this.read(), this.read());
			case [KEY_SIGNATURE     , 2  ]: KeySignature     (readKey());
			case [TIME_SIGNATURE    , 4  ]: TimeSignature    (this.read(), 1 << this.read(), this.read(), this.read());
			case [SEQUENCER_SPECIFIC, 2  ]: SequencerSpecific(this.read(), this.read());
			case [SEQUENCER_SPECIFIC, 4  ]: SequencerSpecific(this.readInt24(), this.read());
			case [type, length]:
				throw 'Unexpected $type length: $length';
		}
	}
}