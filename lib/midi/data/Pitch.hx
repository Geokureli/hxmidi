package midi.data;

abstract Pitch(UInt)
{
	public var octave(get, never):Int;
	public var note(get, never):Note;
	
	inline function get_octave() return Math.floor(this / 12);
	inline function get_note() return new Note(this);
	
	public function new (pitch)
	{
		this = pitch;
	}
	
	inline public function toString()
	{
		return '$note$octave';
	}
}

enum abstract Note(UInt)
{
	static final sharpNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"];
  
	static final flatNames = ["C", "Db", "D", "Eb", "E", "F", "Gb", "G", "Ab", "A", "Bb", "B"];
  
	static final keys = [C_SHARP, F_SHARP, B, E, A, D, G, C, F, B_FLAT, E_FLAT, A_FLAT, D_FLAT, G_FLAT, B];
  
	static inline var COUNT = 12;
	
	var C       = 0;
	var C_SHARP = 1;
	var D_FLAT  = 1;
	var D       = 2;
	var D_SHARP = 3;
	var E_FLAT  = 3;
	var E       = 4;
	var F       = 5;
	var F_SHARP = 6;
	var G_FLAT  = 6;
	var G       = 7;
	var G_SHARP = 8;
	var A_FLAT  = 8;
	var A       = 9;
	var A_SHARP = 10;
	var B_FLAT  = 10;
	var B       = 11;
	var C_FLAT  = 11;
	
	inline public function new (pitch:UInt)
	{
		this = pitch % COUNT;
	}
	
	inline public function validate()
	{
		if (this >= COUNT)
			throw 'Unexpected note: $this';
	}
	
	inline public function toString():String
	{
		return sharpNames[this];
	}
	
	static public function fromAccidentals(numSharps:Int):Note
	{
		return keys[numSharps + 7];
	}
}