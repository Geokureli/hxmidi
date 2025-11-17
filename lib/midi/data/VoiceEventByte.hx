package midi.data;

enum abstract VoiceEventByte(Byte)
{
	var NOTE_OFF         = 0x80;
	var NOTE_ON          = 0x90;
	var KEY_PRESSURE     = 0xA0;
	var CONTROL_CHANGE   = 0xB0;
	var PROGRAM_CHANGE   = 0xC0;
	var CHANNEL_PRESSURE = 0xD0;
	var PITCH_BEND       = 0xE0;
	var SYSTEM           = 0xF0;
	
	public function new (byte:Byte)
	{
		this = byte & 0xF0;
		
		validate();
	}
	
	inline function validate()
	{
		if (isValid(this) == false)
			throw new VoiceEventByteError(this);
	}
	
	public function toString()
	{
		return switch abstract
		{
			case NOTE_OFF        : "NOTE_OFF";
			case NOTE_ON         : "NOTE_ON";
			case KEY_PRESSURE    : "KEY_PRESSURE";
			case CONTROL_CHANGE  : "CONTROL_CHANGE";
			case PROGRAM_CHANGE  : "PROGRAM_CHANGE";
			case CHANNEL_PRESSURE: "CHANNEL_PRESSURE";
			case PITCH_BEND      : "PITCH_BEND";
			case SYSTEM          : "SYSTEM";
		}
	}
	
	static function fromByteSafe(byte:Byte):VoiceEventByte
	{
		return cast (byte & 0xF0);
	}

	static public function isValid(byte:Byte)
	{
		return switch fromByteSafe(byte)
		{
			case NOTE_OFF
				| NOTE_ON
				| KEY_PRESSURE
				| CONTROL_CHANGE
				| PROGRAM_CHANGE
				| CHANNEL_PRESSURE
				| PITCH_BEND
				| SYSTEM: true;
			default: false;
		}
	}
}

class VoiceEventByteError extends midi.errors.InvalidByteError
{
	public function new (byte:Byte, ?runningStatus:Byte)
	{
		super(byte, "VoiceEventByte", runningStatus);
	}
}