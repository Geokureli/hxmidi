package midi.utils;

import haxe.Exception;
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
import midi.data.RunningStatus;
import midi.data.SysExEventByte;
import midi.data.Tempo;
import midi.data.VoiceEventByte;
import midi.events.ErrorEvent;
import midi.events.Event;
import midi.events.MetaEvent;
import midi.events.SysExEvent;
import midi.events.VoiceEvent;

using StringTools;

class Decoder
{
	inline static var MIDI_FILE_HEADER_SIZE:UInt = 0x00000006;
	
	static public function decodeFile(bytes:Bytes):File
	{
		if (bytes.length < 4)
			throw "Empty file";
		
		final data = new ByteReader(bytes);
		
		final head = data.readUtf(4);
		if (head != "MThd")
		{
			final hex = [for (i in 0...4) head.charCodeAt(i).hex()].join("");
			throw 'Invalid MIDI header tag: expected "MThd" got "$head" (0x$hex)';
		}
		
		if (data.readInt() != cast(MIDI_FILE_HEADER_SIZE))
			throw "Invalid MIDI header size: expected 0x00000006";
		
		final format = new FileFormat(data.readUInt16());
		final numTracks:UInt = data.readUInt16();
		final timeDivision:UInt = data.readUInt16();
		
		final tracks:Array<Track> = new Array<Track>();
		
		// decode tracks
		for (i in 0...numTracks)
		{
			final head = data.readUtf(4);
			
			// last byte might be a null byte
			if (data.bytesAvailable == 0)
				break;
			
			if (head != "MTrk")
			{
				final hex = [for (i in 0...4) head.charCodeAt(i).hex()].join("");
				throw 'Invalid MIDI track header tag: expected "MTrk" got "$head" (0x$hex)';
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
		var runningStatus:RunningStatus = None;
		while (data.position < data.length)
		{
			final eventDelta = data.readVariableLengthUInt();
			trackTime += eventDelta;
			
			// do not consume status
			final startPos = data.position;
			final status = data[data.position];
			final eventData = if (VoiceEventByte.isValid(status))
			{
				runningStatus = switch new VoiceEventByte(status)
				{
					case SYSTEM:
						switch runningStatus
						{
							case None: None;
							case Prev(prevStatus): Cleared(prevStatus, status);
							case Cleared(_): runningStatus;
						}
					default:
						Prev(status);
				}
				data.readEventData(true);
			}
			else
			{
				switch runningStatus
				{
					case None:
						Error(new ErrorEvent(ExpectedStatusByte, null, data.bytes.sub(startPos, data.position)));
					case Cleared(prevStatus, systemStatus):
						// add error
						final error = Error(new ErrorEvent(ExpectedStatusByte, prevStatus, data.bytes.sub(startPos, data.position - startPos)));
						events.push({ time: trackTime, data: error });
						// prevent the error on future events
						runningStatus = Prev(prevStatus);
						// then add actual event
						data.readEventData(true, prevStatus);
					case Prev(prevStatus):
						data.readEventData(true, prevStatus);
				}
			}
			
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
	
	inline public function read() return this.read();
	inline public function readInt14() return this.readInt14();
	inline public function readUInt14() return this.readUInt14();
	inline public function readInt16() return this.readInt16();
	inline public function readUInt16() return this.readUInt16();
	inline public function readInt24() return this.readInt24();
	inline public function readUInt24() return this.readUInt24();
	inline public function readBytes(len) return this.readBytes(len);
	inline public function readVariableLengthUInt() return this.readVariableLengthUInt();
	inline public function readUtf(len, ?enc) return this.readUtf(len, enc);
	
	inline public function readPitch():Pitch
	{
		return new Pitch(read());
	}
	
	inline public function readController():ControllerID
	{
		return new ControllerID(read());
	}
	
	inline public function readTempo():Tempo
	{
		return new Tempo(readUInt24());
	}
	
	inline public function readKey():Key
	{
		return new Key(read(), read());
	}
	
	public function readEventData(inFile:Bool = false, ?runningStatus:Byte):EventData
	{
		final startPos = this.position;
		final oldByte = read();
		var statusByte = oldByte;
		
		// for midi running status: see http://everything2.com/user/arfarf/writeups/MIDI+running+status
		if (inFile && runningStatus != null)
		{
			this.position--;
			statusByte = runningStatus;
		}
		
		// MIDI Realtime messages can appear ANYWHERE, even
		// between the two data bytes of a Voice message.
		// TODO: set up handling of real time messages
		
		try
		{
			final type = new VoiceEventByte(statusByte);
			return switch type
			{
				case NOTE_OFF        : Voice(NoteOff        (statusByte.lsb, readPitch(), read()));
				case NOTE_ON         : Voice(NoteOn         (statusByte.lsb, readPitch(), read()));
				case KEY_PRESSURE    : Voice(KeyPressure    (statusByte.lsb, readPitch(), read()));
				case CONTROL_CHANGE  : Voice(ControlChange  (statusByte.lsb, readController(), read()));
				case PITCH_BEND      : Voice(PitchBend      (statusByte.lsb, readInt16()));
				case PROGRAM_CHANGE  : Voice(ProgramChange  (statusByte.lsb, read()));
				case CHANNEL_PRESSURE: Voice(ChannelPressure(statusByte.lsb, read()));
				case SYSTEM          : readMidiSystemEvent(new SysExEventByte(statusByte.lsb), inFile);
			}
		}
		catch (e:ErrorEvent)
		{
			return Error(e);
		}
		catch (e:ErrorEventData)
		{
			return Error({ data: e, runningStatus: runningStatus, bytes: this.rangeClamped(startPos) });
		}
		catch (e)
		{
			this.clamp();
			return Error({ data: Unhandled(e), runningStatus: runningStatus, bytes: this.rangeClamped(startPos) });
		}
	}
	
	function readMidiSystemEvent(type:SysExEventByte, inFile = false):EventData
	{
		return switch type
		{
			case SYS_EX_START  : SysEx(readSysExStartEvent());
			case MIDI_TIME_CODE: SysEx(MidiTimeCode(read()));
			case SONG_POSITION : SysEx(SongPosition(readUInt14()));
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
				Universal(0x7F == byte, channel, readBytes(len - 3).bytes);
			case byte:
				Manufacturer(new ManufacturerID(byte), readBytes(len - 2).bytes);
		}
		
		// gobble the trailing 0xF7
		final trailing = read();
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
			case [CHANNEL_PREFIX    , 1  ]: ChannelPrefix    (read());
			case [MIDI_PORT         , 1  ]: MidiPort         (read());
			case [END_OF_TRACK      , 0  ]: EndOfTrack       ;
			case [SET_TEMPO         , 3  ]: SetTempo         (readTempo());
			case [SMPTE_OFFSET      , 5  ]: SmpteOffset      (read(), read(), read(), read(), read());
			case [KEY_SIGNATURE     , 2  ]: KeySignature     (readKey());
			case [TIME_SIGNATURE    , 4  ]: TimeSignature    (read(), 1 << read(), read(), read());
			case [SEQUENCER_SPECIFIC, 2  ]: SequencerSpecific(read(), read());
			case [SEQUENCER_SPECIFIC, 4  ]: SequencerSpecific(readInt24(), read());
			case [type, length]:
				throw ErrorEventData.InvalidMetaEventData(type, length, readBytes(length).bytes);
		}
	}
}