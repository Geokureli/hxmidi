package midi.data;

enum abstract SysExEventByte(Byte) {
	
	var SYS_EX_START   = 0x0;
	var MIDI_TIME_CODE = 0x1;
	var SONG_POSITION  = 0x2;
	var SONG_SELECT    = 0x3;
	var TUNE_REQUEST   = 0x6;
	var SYS_EX_END     = 0x7;
	var TIMING_CLOCK   = 0x8;
	var START          = 0xA;
	var CONTINUE       = 0xB;
	var STOP           = 0xC;
	var ACTIVE_SENSING = 0xE;
	var SYSTEM_RESET   = 0xF;
	
	public function new (byte:Byte)
	{
		this = byte & 0xF;
		
		validate();
	}
	
	function validate()
	{
		switch abstract
		{
			case SYS_EX_START
				| MIDI_TIME_CODE
				| SONG_POSITION
				| SONG_SELECT
				| TUNE_REQUEST
				| SYS_EX_END
				| TIMING_CLOCK
				| START
				| CONTINUE
				| STOP
				| ACTIVE_SENSING
				| SYSTEM_RESET:
			default:
				throw 'Invalid system exclusive event: $this';
		}
	}
	
	public function toString()
	{
		return switch abstract
		{
			case SYS_EX_START  : "SYS_EX_START";
			case MIDI_TIME_CODE: "MIDI_TIME_CODE";
			case SONG_POSITION : "SONG_POSITION";
			case SONG_SELECT   : "SONG_SELECT";
			case TUNE_REQUEST  : "TUNE_REQUEST";
			case SYS_EX_END    : "SYS_EX_END";
			case TIMING_CLOCK  : "TIMING_CLOCK";
			case START         : "START";
			case CONTINUE      : "CONTINUE";
			case STOP          : "STOP";
			case ACTIVE_SENSING: "ACTIVE_SENSING";
			case SYSTEM_RESET  : "SYSTEM_RESET";
		}
	}
}

class SysExEventByteError extends midi.errors.InvalidByteError
{
	public function new (byte, ?runningStatus)
	{
		super(byte, "SysExEventByte", runningStatus);
	}
}