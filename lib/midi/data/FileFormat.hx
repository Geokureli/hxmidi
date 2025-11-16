package midi.data;

enum abstract FileFormat(Byte)
{
	var SINGLE_TRACK   = 0;
	var MULTIPLE_TRACK = 1;
	var MULTIPLE_SONG  = 2; // a series of type SINGLE_TRACK
	
	inline public function new (format)
	{
		this = format;
		
		if (format.int < 0 || format.int > 2)
			throw 'Invalid format $format';
	}
	
	inline public function toString ()
	{
		return switch abstract
		{
			case SINGLE_TRACK  : "SINGLE_TRACK";
			case MULTIPLE_TRACK: "MULTIPLE_TRACK";
			case MULTIPLE_SONG : "MULTIPLE_SONG";
		}
	}
}
