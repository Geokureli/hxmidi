package midi.data;

import midi.errors.InvalidByteError;

enum abstract MetaEventByte(Byte)
{
	var SEQUENCE_NUM       = 0x00;
	
	var TEXT               = 0x01;
	var COPYRIGHT          = 0x02;
	var TRACK_NAME         = 0x03;
	var INSTRUMENT_NAME    = 0x04;
	var LYRIC              = 0x05;
	var MARKER             = 0x06;
	var CUE_POINT          = 0x07;
	var PROGRAM_NAME       = 0x08;
	var DEVICE_NAME        = 0x09;
	
	var CHANNEL_PREFIX     = 0x20;
	var MIDI_PORT          = 0x21;
	var END_OF_TRACK       = 0x2F;
	var SET_TEMPO          = 0x51;
	var SMPTE_OFFSET       = 0x54;
	var TIME_SIGNATURE     = 0x58;
	var KEY_SIGNATURE      = 0x59;
	var SEQUENCER_SPECIFIC = 0x7F;
	
	public function new (byte:Byte)
	{
		this = byte;
		validate();
	}
	
	public function validate()
	{
		switch abstract
		{
			case SEQUENCE_NUM
				| TEXT
				| COPYRIGHT
				| TRACK_NAME
				| INSTRUMENT_NAME
				| LYRIC
				| MARKER
				| CUE_POINT
				| PROGRAM_NAME
				| DEVICE_NAME
				| CHANNEL_PREFIX
				| MIDI_PORT
				| END_OF_TRACK
				| SET_TEMPO
				| SMPTE_OFFSET
				| KEY_SIGNATURE
				| TIME_SIGNATURE
				| SEQUENCER_SPECIFIC:
			default:
				throw new MetaEventByteError(this);
		}
	}
	
	public function toString ()
	{
		return switch abstract
		{
			case SEQUENCE_NUM      : "SEQUENCE_NUM";
			case TEXT              : "TEXT";
			case COPYRIGHT         : "COPYRIGHT";
			case TRACK_NAME        : "TRACK_NAME";
			case INSTRUMENT_NAME   : "INSTRUMENT_NAME";
			case LYRIC             : "LYRIC";
			case MARKER            : "MARKER";
			case CUE_POINT         : "CUE_POINT";
			case PROGRAM_NAME      : "PROGRAM_NAME";
			case DEVICE_NAME       : "DEVICE_NAME";
			case CHANNEL_PREFIX    : "CHANNEL_PREFIX";
			case MIDI_PORT         : "MIDI_PORT";
			case END_OF_TRACK      : "END_OF_TRACK";
			case SET_TEMPO         : "SET_TEMPO";
			case SMPTE_OFFSET      : "SMPTE_OFFSET";
			case KEY_SIGNATURE     : "KEY_SIGNATURE";
			case TIME_SIGNATURE    : "TIME_SIGNATURE";
			case SEQUENCER_SPECIFIC: "SEQUENCER_SPECIFIC";
		}
	}
}

class MetaEventByteError extends midi.errors.InvalidByteError
{
	public function new (byte, ?runningStatus)
	{
		super(byte, "MetaEventByte", runningStatus);
	}
}