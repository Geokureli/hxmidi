package midi.events;

import haxe.io.Bytes;
import midi.data.Byte;
import midi.data.ManufacturerID;

// TODO: figure out the data
enum SysExEvent
{
	SysExStart(event:SysExStartEvent);
	MidiTimeCode(data:Byte); // TODO: figure out args. Apparently this event is invalid in many players
	SongPosition(data:UInt);// TODO: figure out args
	SongSelect(data:Byte);// TODO: figure out args
	TuneRequest;
	SysExEnd;
	TimingClock;
	Start;
	Continue;
	Stop;
	ActiveSensing;
	SystemReset;
}

enum SysExStartEvent
{
	Manufacturer(id:ManufacturerID, data:Bytes);
	Universal(realTime:Bool, channel:SysExStartEventChannel, data:Bytes);
}

enum SysExStartEventChannel
{
	All;
	Id(id:UInt);
}