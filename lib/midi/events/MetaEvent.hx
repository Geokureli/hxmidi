package midi.events;

import midi.data.Key;
import midi.data.Pitch;
import midi.data.Tempo;

enum MetaEvent
{
	SequenceNumber(num:Int);
	Text(text:String);
	Copyright(text:String);
	TrackName(name:String);
	InstrumentName(name:String);
	Lyric(text:String);
	Marker(name:String);
	CuePoint(name:String);
	// ProgramName;
	// DeviceName;
	
	ChannelPrefix(channel:UInt);
	MidiPort(port:UInt);
	EndOfTrack;
	SetTempo(tempo:Tempo);
	SmpteOffset(hours:UInt, minutes:UInt, seconds:UInt, frames:UInt, frameFractions:UInt);
	TimeSignature(numerator:Int, denominator:Int, clocksPerTick:Int, quarterNoteSize:Int);
	KeySignature(note:Key);
	SequencerSpecific(id:Int, data:Int);
}