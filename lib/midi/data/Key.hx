package midi.data;

import midi.data.Pitch;

enum abstract Key(Int)
{
	static inline var MINOR_BITS = 0x0001;
	static inline var SHARP_BITS = 0x7F00;
	static final keyNames = ["Cb", "Gb", "Db", "Ab", "Eb", "Bb", "F", "C", "G", "D", "A", "E", "B", "F#", "C#"];
	static final notes:Array<Note> = [C_FLAT, G_FLAT, D_FLAT, A_FLAT, E_FLAT, B_FLAT, F, C, G, D, A, E, B, F_SHARP, C_SHARP];
	
	public var note(get, never):Note;
	public var numSharps(get, never):Int;
	public var isMinor(get, never):Bool;
	
	public function new (numSharps:Byte, isMinor:Byte)
	{
		this = numSharps << 8 | isMinor;
	}
	
	inline public function toString():String
	{
		return keyNames[numSharps + 7] + (isMinor ? "m" : "");
	}
	
	inline function get_note()
	{
		return notes[numSharps + 7];
	}
	
	inline function get_numSharps()
	{
		return this & SHARP_BITS;
	}
	
	inline function get_isMinor()
	{
		return this & MINOR_BITS != 0;
	}
}