package midi.events;

import haxe.io.Bytes;
import midi.data.Byte;
import midi.data.ManufacturerID;

// TODO: figure out the data
enum SysExEvent
{
	SysExStart(event:SysExStartEvent);
	MidiTimeCode;
	SongPosition(data1:Byte, data2:Byte);
	SongSelect(data:Byte);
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